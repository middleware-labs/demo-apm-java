package com.example.demo_distributed_tracing;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;
import org.springframework.context.annotation.Bean;
import org.springframework.http.ResponseEntity;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.Collections;

@SpringBootApplication
@RestController
public class DemoDistributedTracingApplication {

	public static void main(String[] args) {
		SpringApplication app = new SpringApplication(DemoDistributedTracingApplication.class);
		app.setDefaultProperties(Collections.singletonMap("server.port", "3000"));
		app.run(args);
	}

	@Bean
	public RestTemplate restTemplate() {
		return new RestTemplate();
	}

	@Configuration
	public class WebConfig implements WebMvcConfigurer {
		@Override
		public void addCorsMappings(CorsRegistry registry) {
			registry.addMapping("/**")
					.allowedOrigins("*")
					.allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
					.allowedHeaders("*");
		}
	}

	@GetMapping("/health")
	public ResponseEntity<String> health() {
		try {
			ResponseEntity<String> response = restTemplate().getForEntity("http://localhost:3001/endpoint", String.class);
			return ResponseEntity.ok(response.getBody());
		} catch (Exception e) {
			System.err.println("Error calling the next service: " + e.getMessage());
			return ResponseEntity.status(500).body("Error calling the next service");
		}
	}

	@GetMapping("/")
	public ResponseEntity<String> root() {
		try {
			ResponseEntity<String> response = restTemplate().getForEntity("http://localhost:3001/endpoint", String.class);
			return ResponseEntity.ok(response.getBody());
		} catch (Exception e) {
			System.err.println("Error calling the next service: " + e.getMessage());
			return ResponseEntity.status(500).body("Error calling the next service");
		}
	}
}