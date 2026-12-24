package com.arquitectura.greeting;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import static org.junit.jupiter.api.Assertions.assertEquals;

class GreetingControllerTest {
    @Test
    void includesActualLocalPort() {
        var request = new MockHttpServletRequest();
        request.setLocalPort(9123);
        var controller = new GreetingController(new DefaultGreetingService(), "replica-a");
        var response = controller.greet(request);
        assertEquals("Hello from port: 9123", response.getBody());
        assertEquals("replica-a", response.getHeaders().getFirst("X-Instance-Id"));
    }
}
