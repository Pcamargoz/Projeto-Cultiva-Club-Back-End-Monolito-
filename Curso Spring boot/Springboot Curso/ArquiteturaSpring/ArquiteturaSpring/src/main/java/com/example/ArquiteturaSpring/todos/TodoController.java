package com.example.ArquiteturaSpring.todos;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("todos")
public class TodoController {


    private TodoService service;

    public TodoController(TodoService service) {
        this.service = service;
    }

    // salvando o todo
    @PostMapping
    public TodoEntity salvar(@RequestBody TodoEntity todo){
        try {
            return this.service.salvar(todo);
        }catch (IllegalArgumentException e){
            var mensagemErro = e.getMessage();
            // pega o erro da url e manda a mensagem que criamos
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, mensagemErro);
        }
    }

    // vai ser na camada raiz porem conforme o id que for passado
    @PutMapping("{id}")
    public void atualizarStatus(@PathVariable ("id") Integer id,
                                @RequestBody TodoEntity todo){
        todo.setId(id);
        service.atualizarStatus(todo);
    }

    // vai ser na camada raiz porem conforme o id que for passado
    @GetMapping("{id}")
    public TodoEntity buscar(@PathVariable("id") Integer id){
        return service.buscarPorId(id);
    }


}
