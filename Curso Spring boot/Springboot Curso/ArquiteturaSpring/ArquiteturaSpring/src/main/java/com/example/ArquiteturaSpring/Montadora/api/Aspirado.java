package com.example.ArquiteturaSpring.Montadora.api;

import org.springframework.beans.factory.annotation.Qualifier;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@Retention(RetentionPolicy.RUNTIME)
// tipo de propriedades que ela vai funcionar , aparecer
// ou seja posso usar em "cima de "
@Target({ElementType.FIELD, ElementType.METHOD})
// a annotatio vai injetar o motor aspirado com essa anotação
@Qualifier("motorAspirado")
public @interface Aspirado {

}
