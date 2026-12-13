package com.example.Produtosapi.repository;

import com.example.Produtosapi.model.Produto;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// classe encpsuladora
// classe que vai fazer operações com o banco de Dados
// preciso falar o tipo da entidade e o tipo do id
public interface ProdutoRepository extends JpaRepository<Produto, String>{


    // uma lista que retorna tudo que tiver o nome que passar
    List<Produto> findByNome(String nome);

}
