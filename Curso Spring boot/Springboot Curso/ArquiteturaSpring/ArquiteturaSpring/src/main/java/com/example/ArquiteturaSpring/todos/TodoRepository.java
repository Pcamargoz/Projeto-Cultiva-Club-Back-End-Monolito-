package com.example.ArquiteturaSpring.todos;

import org.springframework.data.jpa.repository.JpaRepository;

public interface TodoRepository extends JpaRepository<TodoEntity, Integer> {

    // so quer saber se existe
    boolean existsByDescricao(String descricao);

}
