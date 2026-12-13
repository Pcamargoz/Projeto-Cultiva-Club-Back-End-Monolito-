package com.example.ArquiteturaSpring;

import org.springframework.boot.Banner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.core.env.ConfigurableEnvironment;

@SpringBootApplication
// posso implementar proridades que estao no properties
@EnableConfigurationProperties
public class Application {

	public static void main(String[] args) {
		//SpringApplication.run(Application.class, args);
        SpringApplicationBuilder builder = new SpringApplicationBuilder(Application.class);
        builder.run(args);
        builder.bannerMode(Banner.Mode.OFF);

        //todos os beans podem ser definido como true ou false
        //builder.lazyInitialization(true);

        // contexto da aplicação ja criada
        ConfigurableApplicationContext applicationContext = builder.context();

       // var produtoRepository = applicationContext.getBean("produtoRepository");

        // Usar perfis
        builder.profiles("producao");

        // pegando contexto da propriedade
        ConfigurableEnvironment environment = applicationContext.getEnvironment();

        String applicationName = environment.getProperty("spring.application.name");
        System.out.println("Nome da Aplicação : " + applicationName);

        AppProperties properties = applicationContext.getBean(AppProperties.class);
        System.out.println(properties.getValor1());

        ExemploValue value = applicationContext.getBean(ExemploValue.class);
        value.impirmirVariavel();


	}

}
