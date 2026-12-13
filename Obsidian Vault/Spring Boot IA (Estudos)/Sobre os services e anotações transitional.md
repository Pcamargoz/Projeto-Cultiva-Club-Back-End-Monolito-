Nos services, utilizar a anotação `@Transactional` é muito importante quando precisamos garantir a consistência de uma operação. O Spring passa a gerenciar aquela transação, garantindo que o método seja concluído corretamente dentro do contexto transacional.

Dessa forma, caso ocorra uma exceção ou alguma inconsistência durante o processo, a transação pode sofrer um **rollback**, desfazendo as alterações realizadas e evitando que o banco fique em um estado inconsistente.

Isso é especialmente importante em métodos que realizam várias operações dependentes entre si, garantindo que o processo seja tratado de forma **atômica e segura**.