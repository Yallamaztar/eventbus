# GSC Event System for Plutonium T6 (Black Ops II)

## Overview
Makes GSC events easy 😎

---

## Features
- Event binding with `bind()`
- One-time listeners with `bind_once()`
- Event emission with arguments using `emit()`
- Listener removal with `off()`
- Threaded event handlers (non-blocking execution)
- Supports multiple listeners per event

---

## API Reference

### `bind(event, callback)`
Binds a callback to an event.

- **event**: Event name to listen for  
- **callback**: Function executed when event is emitted  
- **Returns**: Unique listener ID  

---

### `bind_once(event, callback)`
Binds a callback that triggers only once.

- **event**: Event name  
- **callback**: Function executed once  

---

### `emit(event, ...args)`
Emits an event and optionally passes arguments to listeners.

- **event**: Event name  
- **...args**: Optional arguments passed to callbacks  

---

### `off(id)`
Removes an event listener.

- **id**: Listener ID returned by `bind()`

---

## Example Usage

```cpp
#include scripts\events;
#include scripts\strings;

init() {

    // Bind persistent listeners
    id1 = bind("test_event_1", ::test_1);
    id2 = bind("test_event_2", ::test_2);

    // Emit event without arguments
    emit("test_event_1");

    wait 0.01;

    // Emit event with arguments
    emit("test_event_2", "Hello", "World");

    // Remove listener
    off(id2);

    // One-time listener
    bind_once("test_event_3", ::test_once);

    emit("test_event_3");
    emit("test_event_3"); // won't trigger again
}

test_1() {
    println("test_1: Hello, World!");
}

test_2(a, b) {
    printlnf("test_2: %s, %s!", a, b);
}

test_once() {
    println("Runs only once.");
}
```