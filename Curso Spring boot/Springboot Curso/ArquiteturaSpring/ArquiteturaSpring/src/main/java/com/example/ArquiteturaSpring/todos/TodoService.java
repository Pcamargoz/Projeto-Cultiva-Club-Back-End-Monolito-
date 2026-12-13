package com.example.ArquiteturaSpring.todos;

import org.springframework.stereotype.Service;

// Essa classe vai injetar no conteiner para usar mais a frente
@Service
public class TodoService {

    private TodoRepository repository;
    private TodoValidator validator;
    private MailSender mailSender;

    // spring vai injetar para gente e tem que estar no construtor
    public TodoService(TodoRepository repository, TodoValidator validator,
                       MailSender mailSender) {
        this.repository = repository;
        this.validator = validator;
        this.mailSender = mailSender;
    }


    public void atualizarStatus(TodoEntity todo){
        repository.save(todo);
        String status = todo.getConcluido() == Boolean.TRUE ? "Concluido" : "Não concluido";
        mailSender.enviar("Todo de código " + todo.getDescricao() + " foi atualizado para " + status);
    }

    public TodoEntity salvar(TodoEntity novoTodo){
        validator.validar(novoTodo);
        return repository.save(novoTodo);
    }

    public TodoEntity buscarPorId(Integer id){
        // retorna o repositorio ou nulo
        return repository.findById(id).orElse(null);
    }


}
