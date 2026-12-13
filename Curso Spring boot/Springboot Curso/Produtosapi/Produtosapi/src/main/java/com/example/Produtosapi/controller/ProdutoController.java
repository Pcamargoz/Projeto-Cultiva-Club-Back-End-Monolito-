package com.example.Produtosapi.controller;

import com.example.Produtosapi.model.Produto;
import com.example.Produtosapi.repository.ProdutoRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

// vai dizer que a classe vai receber requisições http
@RestController
// url raiz aonde toda a classe vai trabalhar
@RequestMapping("produtos")
public class ProdutoController {

    private ProdutoRepository produtoRepository;

    public ProdutoController(ProdutoRepository produtoRepository) {
        this.produtoRepository = produtoRepository;
    }

    @PostMapping
    public Produto salvar(@RequestBody Produto produto){
        System.out.println("Produto Recebido : " + produto);

        // gerando um codigo aleatorio para o produto com um metodo estatico
        var id = UUID.randomUUID().toString();
        produto.setId(id);

        // salvando depois de setar o id
        produtoRepository.save(produto);
        return produto;
    }

    // vai ser um parametro
    @GetMapping("/{id}")
    // o path variable ele quer dizer que e um parametro para se encaixar no parametro
    public Produto obterPorId(@PathVariable("id") String id){

        // o var desseja criar uma variavel apartir disso
        //Optional<Produto> produto = produtoRepository.findById(id);

        // se tiver presente ele retorna o produto caso contratio nulo
        //return produto.isPresent() ? produto.get() : null;

        // resume tudo a cima
        return produtoRepository.findById(id).orElse(null);
    }

    @DeleteMapping("{id}")
    public void deletar(@PathVariable String id){
        produtoRepository.deleteById(id);
    }

    @PutMapping("/{id}")
    public void atualizar(@PathVariable("id") String id, @RequestBody Produto produto){
        produto.setId(id);
        // usa tanto para salvar quanto para atualizar
        // tendo id ele vai achar o produto la no banco e vai atualizar
        produtoRepository.save(produto);
    }

    // e vai tirar um get a partir da raiz
    @GetMapping
    // o RequestParam pelo o que ele vai pesquisar na url
    public List<Produto> buscar(@RequestParam("nome") String nome){
       return produtoRepository.findByNome(nome);


    }
}
