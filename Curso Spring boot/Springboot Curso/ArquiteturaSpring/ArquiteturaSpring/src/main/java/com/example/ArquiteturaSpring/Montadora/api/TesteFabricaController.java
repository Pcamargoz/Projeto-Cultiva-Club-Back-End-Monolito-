package com.example.ArquiteturaSpring.Montadora.api;


import com.example.ArquiteturaSpring.Montadora.CarroStatus;
import com.example.ArquiteturaSpring.Montadora.Chave;
import com.example.ArquiteturaSpring.Montadora.HondaHRV;
import com.example.ArquiteturaSpring.Montadora.Motor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/carros")
public class TesteFabricaController {

    // me de um objeto do tipo motor e injete aqui para mim utilizar
    @Autowired

    // indicando o nome do bean que eu quero passar
    //@Qualifier("motorEletrico")

    @Aspirado
    private Motor motor;

    @PostMapping
    public CarroStatus ligarCarro(@RequestBody Chave chave){
        var carro = new HondaHRV(motor);
        return carro.darIgnicao(chave);


    }
}
