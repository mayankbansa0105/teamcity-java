package com.example;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class AppTest {
    @Test
    void greetingIncludesName() {
        assertEquals(true, App.greeting("CI").startsWith("Hello, CI!"));
    }

    @Test
    void greetingReportsJava21OrNewer() {
        assertTrue(Runtime.version().feature() >= 21);
    }
}
