package com.example.ArquiteturaSpring.Montadora;

import java.awt.*;

public class HondaHRV extends Carro{

    // por ter extendido ele e considerado um carro com nome diferente
    public HondaHRV(Motor motor) {
        super(motor);
        setModelo("HRV");
        // tags para ser construido com o carro
        setCor(Color.BLACK);
        setMontadora(Montadora.HONDA);
    }

}
