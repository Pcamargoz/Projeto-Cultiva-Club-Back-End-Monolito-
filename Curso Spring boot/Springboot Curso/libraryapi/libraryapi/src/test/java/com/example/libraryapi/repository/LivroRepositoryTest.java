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
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
class LivroRepositoryTest {

    @Autowired
    LivroRepository repository;
    @Autowired
    AutorRepository autorRepository;

    @Test
    void salvarTeste(){

        Livro livro = new Livro();
        livro.setIsbn("23023-12120");
        livro.setPreco(BigDecimal.valueOf(100));
        livro.setGenero(GeneroLivro.CIENCIA);
        livro.setDataPublicacao(LocalDate.of(1980,1,5));
        livro.setTitulo("leis de newton");

        /*Autor autor = new Autor();
        autor.setNome("Joao");
        autor.setNacionalidade("Brasileira");
        autor.setDataNascimento(LocalDate.of(1951,10,2));*/


        // achando o autor e armazenando ele para que e a gente possa associa ele ao livro
        Autor autor = autorRepository
                .findById(UUID.fromString("5a276588-e6cc-4b2a-9736-410314f8012e"))
                        .orElse(null);

        //autorRepository.save(autor);

        // associando o autor ao livro

        livro.setAutor(autor);

       repository.save(livro);
    }

    @Test
    void atualizarAutorDoLivro(){
        UUID id = UUID.fromString("7b2ea3c2-7766-4c61-948b-24a646f2e2a5");
        var livroParaAtualizar = repository.findById(id).orElse(null);
        UUID idAutor = UUID.fromString("ed3be5c3-5ca9-4f5d-92b2-47cc6e8a2bd0");
        Autor autorNovo = autorRepository.findById(idAutor).orElse(null);
        livroParaAtualizar.setAutor(autorNovo);

        repository.save(livroParaAtualizar);
    }

    @Test
    void deletar(){
        // so colocar o id do livro que quer excluir
        // com o cascade on ele exclui o autor tambem

        /*List<UUID> ids = List.of(
                UUID.fromString("1ce0dfe5-65d4-4c9f-921a-49b732da8ba5"),
                UUID.fromString("7b2ea3c2-7766-4c61-948b-24a646f2e2a5"),
                UUID.fromString("d22bec16-3910-45c2-bcdb-6e944de1d9d6"),
                UUID.fromString("e2da206a-fa89-4cd0-ac4e-8b0fc06f0210"),
                UUID.fromString("f373be43-78d5-4e0a-917b-3960d9314824")
        );*/

        var id = UUID.fromString("a6b2bbd7-4e63-40a9-88e1-c2d8c8092b9f");
        repository.deleteById(id);
    }

    @Test
    // vou abrir uma transação "Janela com banco"
    // so vai fechar a transação quando terminar a consulta
    @Transactional
    void buscarLivroTest(){
        UUID id = UUID.fromString("d22bec16-3910-45c2-bcdb-6e944de1d9d6");
        Livro livro = repository.findById(id).orElse(null);
        System.out.println("Livro:");
        System.out.println(livro.getTitulo());
        System.out.println("Autor:");
        System.out.println(livro.getAutor().getNome());
    }

    @Test
    void pesquisaportitulotest(){
        // buscando pelo titulo
        List<Livro> lista = repository.findByTitulo("");

        lista.forEach(System.out::println);
    }

    /*@Test
    void pesquisaporIsbntest(){
        // buscando pelo titulo
        List<Livro> lista = repository.findByisbn("");

        lista.forEach(System.out::println);
    }*/

    @Test
    void pesquisaporPrecoETitulotest(){
        var preco = BigDecimal.valueOf(204.00);
        // buscando pelo titulo e preço
        List<Livro> lista = repository.findByTituloAndPreco("", preco);

        lista.forEach(System.out::println);
    }

    @Test
    void listarLivrosComQueryJPQL() {
        var resultado = repository.listarTodos();
        resultado.forEach(System.out::println);
    }

    @Test
    void listarAutoresDoLivro() {
        var resultado = repository.listarAutoresDosLivros();
        resultado.forEach(System.out::println);
    }

    @Test
    void listarTitulosDeLivrosDeNomesDiferentes() {
        var resultado = repository.listarNomesDiferentesLivros();
        resultado.forEach(System.out::println);
    }

    @Test
    void listarLivrosDeAutoresBrasileiros() {
        var resultado = repository.listarAutoresDosLivros();
        resultado.forEach(System.out::println);
    }

    @Test
    void ListarPorGeneroQueryParamTest(){
        var resultado = repository.findByGenero(GeneroLivro.FICCAO, "dataPublicacao");
        resultado.forEach(System.out::println);
    }

    @Test
    void deletePorGeneroTest(){
        repository.deleteByGenero(GeneroLivro.CIENCIA);
    }

    @Test
    void updateDataPublicacaoTest(){
        repository.updateData(LocalDate.of(2000,1,1));
    }

}