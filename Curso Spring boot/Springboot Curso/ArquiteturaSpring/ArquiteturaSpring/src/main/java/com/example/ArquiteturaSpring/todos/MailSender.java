package com.example.ArquiteturaSpring.todos;

import org.springframework.stereotype.Component;

// @lazy pode ser usado aqui
@Component
public class MailSender {
    public void enviar(String mensagem){
        System.out.println("Enviado e-mail: " + mensagem);
    }
}
