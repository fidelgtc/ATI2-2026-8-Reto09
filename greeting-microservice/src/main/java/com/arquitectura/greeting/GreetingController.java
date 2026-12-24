package com.arquitectura.greeting;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class GreetingController {
    private final GreetingService service;

    private final String instanceId;

    public GreetingController(GreetingService service, @Value("${eureka.instance.instance-id}") String instanceId) {
        this.instanceId = instanceId;
        this.service = service;
    }

    @GetMapping("/greet")
    public ResponseEntity<String> greet(HttpServletRequest request) {
        return ResponseEntity.ok().header("X-Instance-Id", instanceId)
                .body(service.greet(request.getLocalPort()));
    }
}
