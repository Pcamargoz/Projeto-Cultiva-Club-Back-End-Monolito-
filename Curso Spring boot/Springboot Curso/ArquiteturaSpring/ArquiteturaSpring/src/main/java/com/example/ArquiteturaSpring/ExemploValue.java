package com.example.ArquiteturaSpring;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class ExemploValue {
    @Value("${app.config.variavel}")
    private String variavel;

    public void impirmirVariavel(){
        System.out.println(variavel);
    }

}
