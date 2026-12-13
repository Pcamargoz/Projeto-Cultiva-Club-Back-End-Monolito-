package com.example.ArquiteturaSpring.todos;

import org.springframework.stereotype.Component;

// o Spring vai fazer a magica de injetar ele nas classes para
// que a gente use ele normalmente sem precisar a fazer a mão
@Component
public class TodoValidator {

    public TodoValidator(TodoRepository repository) {
        this.repository = repository;
    }

    private TodoRepository repository;

    public void validar(TodoEntity todo){
        if(existeTodoComEssaDesc(todo.getDescricao())){
            throw new IllegalArgumentException("Ja existe um todo com essa descricao");
        }
    }

    private boolean existeTodoComEssaDesc(String descricao){
        return repository.existsByDescricao(descricao);
    }


}
