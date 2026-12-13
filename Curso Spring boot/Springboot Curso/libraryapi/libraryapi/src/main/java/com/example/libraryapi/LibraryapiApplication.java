package com.example.libraryapi;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@SpringBootApplication
@EnableJpaAuditing
public class LibraryapiApplication {

    public static void main(String[] args) {

        // apenas inicia a aplicação Spring
        SpringApplication.run(LibraryapiApplication.class, args);

        // ❌ NÃO precisa pegar contexto manualmente
        // ❌ NÃO precisa chamar repository aqui
        // ❌ Isso atrapalha o ciclo normal do Spring
    }
}
