package com.example.libraryapi.repository;

import com.example.libraryapi.model.Autor;
import com.example.libraryapi.model.GeneroLivro;
import com.example.libraryapi.model.Livro;
import jakarta.transaction.Transactional;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

// Testes
@SpringBootTest
public class AutorRepositoryTest {

    // injetando o repositorio na variavel para podermos usar
    @Autowired
    AutorRepository repository;

    @Autowired
    LivroRepository livroRepository;

    @Test
    public void salvarTest(){
        Autor autor = new Autor();
        autor.setNome("Maria");
        autor.setNacionalidade("Brasileira");
        autor.setDataNascimento(LocalDate.of(1951,01,31));

        var autorsalvo = repository.save(autor);
        System.out.println("Autor salvo: " + autorsalvo.getId());
    }

    @Test
    public void atualizarTest(){
        // Lendo o universal id como string
        var id = UUID.fromString("8f472512-4a2f-4e65-b58a-540dda06877c");
        // pode ser que exista ou não
        Optional<Autor> possivelautor = repository.findById(id);
        if(possivelautor.isPresent()){
            Autor autorencontrado = possivelautor.get();
            System.out.println("Possivel autor: " + possivelautor.get());
            autorencontrado.setDataNascimento(LocalDate.of(1960,1,30));
            //tanto salva como atualiza
            repository.save(autorencontrado);

        }
    }
    @Test
    public void listarTest(){
        List<Autor> list = repository.findAll();
        // pegando os objetos da lista e imprimindo
        list.forEach(System.out::println);
    }
    @Test
    public void countTest(){
        System.out.println("Contagem de autores" + repository.count());
    }

    @Test
    public void deleteTest(){

        List<UUID> ids = List.of(
                UUID.fromString("6fbc0c0d-0c1d-46cb-a23c-3053760858d7"),
                UUID.fromString("55f05c9c-9d9c-4cd9-93db-bbeb7744562e"),
                UUID.fromString("3a3628bc-7416-4fcf-9d30-214f251fec63"),
                UUID.fromString("e91e42db-3b6a-41e0-a96d-664284fb0086")
        );

        repository.deleteAllById(ids);
    }

    @Test
    void salvarAutorComLivroTest(){
        Autor autor = new Autor();
        autor.setNome("Antonio");
        autor.setNacionalidade("Americana");
        autor.setDataNascimento(LocalDate.of(1970,8,12));

        Livro livro = new Livro();
        livro.setIsbn("21023-12160");
        livro.setPreco(BigDecimal.valueOf(205));
        livro.setGenero(GeneroLivro.MISTERIO);
        livro.setDataPublicacao(LocalDate.of(1999,3,4));
        livro.setTitulo("O roubo da casa assombrada");
        livro.setAutor(autor);

        Livro livro2 = new Livro();
        livro2.setIsbn("99999-12160");
        livro2.setPreco(BigDecimal.valueOf(650));
        livro2.setGenero(GeneroLivro.MISTERIO);
        livro2.setDataPublicacao(LocalDate.of(1975,3,10));
        livro2.setTitulo("O roubo da casa assombrada");
        livro2.setAutor(autor);

        autor.setLivros(new ArrayList<>());
        autor.getLivros().add(livro);
        autor.getLivros().add(livro2);

        repository.save(autor);
        // ele coloca na lista e depois salva os livros com o saveall para que possa ser salvo
        // como livro

        // salvar uma lista
        livroRepository.saveAll(autor.getLivros());
    }
    @Test
    void mostrarLivroAutor(){
        var id = UUID.fromString("5a276588-e6cc-4b2a-9736-410314f8012e");
        // pegando o id do autor pelo id do livroe armazenando em uma variavel
        var autor = repository.findById(id).get();

        // buscar o livro do autor
        List<Livro> livrosLista = livroRepository.findByAutor(autor);
        // setando os livros que achamos na lista do escopo da entidade
        autor.setLivros(livrosLista);
        // pegando os livros que estao guardados la e imprimindo aqui
        autor.getLivros().forEach(System.out::println);
    }
    @Test
    void deletarTodosOsLivrosDoAutor() {
        UUID autorId = UUID.fromString("SEU_UUID_AQUI");

        Autor autor = repository.findById(autorId)
                .orElseThrow();

        // lista com todos os livros daquele autor
        List<Livro> livros = livroRepository.findByAutor(autor);

        // remove todos
        livroRepository.deleteAll(livros);

        // regra de negócio
        if (autor.getLivros().isEmpty()) {
            repository.delete(autor);
        }
    }

}
