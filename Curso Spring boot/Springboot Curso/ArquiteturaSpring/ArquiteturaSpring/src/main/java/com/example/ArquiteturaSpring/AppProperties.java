package com.example.ArquiteturaSpring;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

// ta sendo representada por que vai usar especialmente o properties
// ou seja representa uma classe de configuração da api
@Configuration
// vai jogar os valores aqui
@ConfigurationProperties(prefix = "app.config")
public class AppProperties {
    private String variavel;
    private Integer valor1;

    public String getVariavel() {
        return variavel;
    }

    public void setVariavel(String variavel) {
        this.variavel = variavel;
    }

    public Integer getValor1() {
        return valor1;
    }

    public void setValor1(Integer valor1) {
        this.valor1 = valor1;
    }


}
