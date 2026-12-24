package com.arquitectura.greeting;

import org.springframework.stereotype.Service;

@Service
public class DefaultGreetingService implements GreetingService {
    public String greet(int port) {
        return "Hello from port: " + port;
    }
}
