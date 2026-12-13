package com.example.libraryapi.repository;

import com.example.libraryapi.model.Autor;
import com.example.libraryapi.model.GeneroLivro;
import com.example.libraryapi.model.Livro;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository responsável por operações de persistência
 * e consultas da entidade Livro.
 */
public interface LivroRepository extends JpaRepository<Livro, UUID>, JpaSpecificationExecutor<Livro> {

    /**
     * Busca todos os livros de um determinado autor.
     * SQL equivalente:
     * select * from livro where id_autor = ?
     */
    List<Livro> findByAutor(Autor autor);

    /**
     * Busca livros pelo título exato.
     * select * from livro where titulo = ?
     */
    List<Livro> findByTitulo(String titulo);

    /**
     * Busca livros pelo ISBN.
     * select * from livro where isbn = ?
     */
    Optional<Livro> findByIsbn(String isbn);

    /**
     * Busca livros pelo título e preço.
     * select * from livro where titulo = ? and preco = ?
     */
    List<Livro> findByTituloAndPreco(String titulo, BigDecimal preco);

    /**
     * Busca livros pelo título OU ISBN,
     * ordenando o resultado pelo título.
     * select * from livro where titulo = ? or isbn = ? order by titulo
     */
    List<Livro> findByTituloOrIsbnOrderByTitulo(String titulo, String isbn);

    /**
     * Busca livros cuja data de publicação esteja
     * entre duas datas.
     * select * from livro where data_publicacao between ? and ?
     */
    List<Livro> findByDataPublicacaoBetween(LocalDate inicio, LocalDate fim);

    /**
     * Consulta JPQL que retorna todos os livros
     * ordenados por título e preço.
     *
     * JPQL trabalha com entidades e atributos,
     * não com nomes de tabelas ou colunas.
     */
    @Query("select l from Livro l order by l.titulo, l.preco")
    List<Livro> listarTodos();

    /**
     * select a.*
     * from livro l
     * join autor a on a.id = l.id_ator
     *
     * Por a gente ja ter falado na join colum o autor
     * aqui ele so puxa de la
     *
     * vai retornar todos os autores que tiverem livros
     */
    @Query(" select a from Livro l join l.autor a ")
    List<Autor> listarAutoresDosLivros();

    @Query(" select distinct l.titulo from Livro l ")
    List<String> listarNomesDiferentesLivros();

    // fazer query grande sem precisar de concatenação
    @Query("""
            select l.genero
            from Livro l
            join l.autor a
            where a.nacionalidade = 'Brasileira'
            order by l.genero
            """)
    List<String> listarGenerosAutoresBrasileiros();


    // ele esta colocando o que estamos pegando do objeto ali na query
    // ali na query estamos falando qual variavel verificar para executar a Query
    // named parameters -> parametros nomeados
    @Query("select l from Livro l where l.genero = :genero order by :paramOrdenacao")
    List<Livro> findByGenero(
            @Param("genero")GeneroLivro generoLivro,
            @Param("paramOrdenacao") String nomePropriedade);

    // Positional parameters
    // para querys mais simples podemos indicar as posições
    // o nome da propriedade a gente indica pelo o que queros ordernar falando o nomme da coluna
    // na qual queremos ordenar
    @Query(" select l from Livro l where l.genero = ?1 order by ?2 ")
    List<Livro> findByGeneroPositonalParameters(GeneroLivro generoLivro, String nomePropriedade);

    @Modifying
    // vai abrir uma transação para fazer o que esta sendo pedido
    // e depois da um commit e um rollback
    @Transactional
    // exemplo de JPQL
    @Query(" delete from Livro where genero = ?1 ")
    void deleteByGenero(GeneroLivro genero);


    @Modifying
    @Transactional
    @Query(" update Livro set dataPublicacao = ?1 ")
    void updateData(LocalDate novaData);

    // se existir qualquer livro cadastrado nesse autor
    boolean existsByAutor(Autor autor);

}
