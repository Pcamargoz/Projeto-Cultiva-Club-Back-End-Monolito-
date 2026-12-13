package com.example.Produtosapi.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

// vai representar os dados de um produto

//O entity esta dizendo que e uma entidade jpa
@Entity

//@Table(name = "Nome da table") tambem funciona com table
@Table

public class Produto {

    // para caso o nome no banco de dados seja diferente

    //@Column (name = "Codigo")
    @Id// chave primaria
    @Column
    private String id;

    @Column
    private String nome;

    @Column
    private String descricao;

    @Column
    private double preco;

    @Override
    public String toString() {
        return "Produto{" +
                "id='" + id + '\'' +
                ", nome='" + nome + '\'' +
                ", descricao='" + descricao + '\'' +
                ", preco=" + preco +
                '}';
    }



    public double getPreco() {
        return preco;
    }

    public void setPreco(double preco) {
        this.preco = preco;
    }

    public String getDescricao() {
        return descricao;
    }

    public void setDescricao(String descricao) {
        this.descricao = descricao;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        this.nome = nome;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }



}
