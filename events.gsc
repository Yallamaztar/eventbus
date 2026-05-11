/*
 * ==================================================================
 * GSC Event System / Event Bus Library for Plutonium T6 (Black Ops II)
 *
 * An event handling system for GSC, enabling bind/emit style
 * communication between scripts using threaded listeners.
 * ==================================================================
 * API Reference (refer to each function implementation for detailed documentation and usage)
 *
 * Core API:
 *   - bind(event, callback)
 *   - bind_once(event, callback)
 *   - off(id)
 *   - emit(event, ...args)
 *
 * Internal Functions:
 *   - _create_event(event, callback, thread, id)
 *   - _create_event_handler(event, callback, id)
 *   - _create_once_event_handler(event, callback)
 *   - _next_id()
 * ==================================================================
 * Example Usage:
 * ```
 * #include scripts\events;
 * #include scripts\strings;
 *
 * init() {
 *     // binding callbacks to events
 *     id1 = bind("test_event_1", ::test_1);
 *     id2 = bind("test_event_2", ::test_2);
 *
 *     // emitting event without arguments
 *     emit("test_event_1");
 *
 *    wait 0.01;
 *
 *    // emitting event with arguments
 *    emit("test_event_2", "Hello", "World");
 *
 *    // turn off the event listener for `test_event_2`
 *    off(id2);
 *
 * }
 *
 * test_1() {
 *     println("test_1: Hello, World!");
 * }
 *
 * test_2(a, b) {
 *     printlnf("test_2: %s, %s!", a, b);
 * }
 * ```
 * ==================================================================
 */

#define event_listeners level._event_listeners
#define event_id level._event_id

/*
 * bind(event, callback) Binds a callback to an event
 *
 * Params:
 *   event - The event name
 *   callback - The function to call when the event is emitted
 *
 * Returns:
 *   The ID of the bound event listener
 */
bind(event, callback) {
    id = _next_id();

    t = level thread _create_event_handler(event, callback, id);

    if (!isdefined(event_listeners)) {
        event_listeners = [];
    }

    ev = _create_event(event, callback, t, id);
    event_listeners[event_listeners.size] = ev;
    return id;
}

/*
 * bind_once(event, callback) Binds a callback to an event that will only be called once
 *
 * Params:
 *   event - The event name
 *   callback - The function to call when the event is emitted
 */
bind_once(event, callback) {
    level thread _create_once_event_handler(event, callback);
}

/*
 * emit(event, ...args) Emits an event with optional arguments
 *
 * Params:
 *   event - The event name
 *   ...args - Optional arguments to pass to the callback
 */
emit(event, a, b, c, d, e, f, g, h, i, j, k, l, m, n) {
    level notify(event, a, b, c, d, e, f, g, h, i, j, k, l, m, n);
}

/*
 * off(id) Turns off an event listener by its ID
 *
 * Params:
 *   id - The ID of the event listener to turn off
 */
off(id) {
    if (!isdefined(event_listeners)) {
        return;
    }

    for (i = 0; i < event_listeners.size; i++) {
        entry = event_listeners[i];
        if (isdefined(entry) && entry.id == id) {
            entry.t notify("event_off_" + id);
            event_listeners[i] = event_listeners[event_listeners.size - 1];
            event_listeners[event_listeners.size - 1] = undefined;
            return;
        }
    }
}

// _create_event(event, callback, t, id) Creates an event structure
_create_event(event, callback, t, id) {
    ev = spawnstruct();
    ev.id = id;
    ev.event = event;
    ev.callback = callback;
    ev.t = t;
    return ev;
}

// _next_id() Generates the next unique ID for an event listener
_next_id() {
    if (!isdefined(event_id)) {
        event_id = 0;
    }
    id = event_id;
    event_id++;
    return id;
}

// _create_event_handler(event, callback, id) Creates an event handler
_create_event_handler(event, callback, id) {
    level endon("game_ended");
    self endon("event_off_" + id);
    for (;;) {
        level waittill(event, a, b, c, d, e, f, g, h, i, j, k, l, m, n);
        thread [[callback]](a, b, c, d, e, f, g, h, i, j, k, l, m, n);
    }   
}

// _create_once_event_handler(event, callback) Creates a one-time event handler
_create_once_event_handler(event, callback) {
    level endon("game_ended");
    for (;;) {
        level waittill(event, a, b, c, d, e, f, g, h, i, j, k, l, m, n);
        thread [[callback]](a, b, c, d, e, f, g, h, i, j, k, l, m, n);
        break;
    }
}