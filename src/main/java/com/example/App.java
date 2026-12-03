package com.example;

public class App {
    public static String greeting(String name) {
        return "Hello, " + name + "! Running on Java " + Runtime.version().feature();
    }

    public static void main(String[] args) {
        String name = args.length > 0 ? args[0] : "World";
        System.out.println(greeting(name));
    }
}
