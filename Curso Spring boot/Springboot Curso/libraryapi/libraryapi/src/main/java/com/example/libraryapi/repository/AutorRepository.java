package com.example.libraryapi.repository;

import com.example.libraryapi.model.Autor;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

// nao preciso colocar anotação para ser injetado no container do spring pois
// ele ja e um repository que esta extendendo o jpa
public interface AutorRepository extends JpaRepository<Autor, UUID>{


    List<Autor> findByNome(String nome);
    List<Autor> findByNacionalidade(String nacionalidade);
    List<Autor> findByNomeAndNacionalidade(String nome, String nacionalidade);

    // poderia usar boolean existby , por que ele e aceito pelo query methods
    Optional<Autor> findByNomeAndDataNascimentoAndNacionalidade(
            String nome,
            LocalDate dataNascimento,
            String nacionalidade
    );





}
