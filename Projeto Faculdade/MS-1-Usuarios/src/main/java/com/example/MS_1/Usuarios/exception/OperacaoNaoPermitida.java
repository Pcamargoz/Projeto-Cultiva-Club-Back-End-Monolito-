package com.example.MS_1.Usuarios.exception;

public class OperacaoNaoPermitida extends RuntimeException {
  public OperacaoNaoPermitida(String message) {
    super(message);
  }
}
