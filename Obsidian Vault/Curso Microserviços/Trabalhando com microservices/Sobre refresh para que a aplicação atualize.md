Dentro da classe responsavel por configurar a sua aplicação e possivel que a gente coloque uma anotação que ela atualize a nossa aplicação sem que a gente reinicie o deploy da nossa aplicação.
Porém não e tão automatico assim.

![[Pasted image 20260806210942.png]]

O refresh scope ele necessita que seja feito um post em um dos endpoins exposto pela dependência do actuator que e o endpoint de refresh da aplicação aonde faz com que após algum commit , push em um repo que a aplicação esta configurada a aplicação e atualizada. 

![[Pasted image 20260806211115.png]]