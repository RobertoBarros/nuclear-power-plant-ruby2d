# Nuclear Power Plant

Projeto Ruby2D gerenciado com Bundler. `main.rb` é o ponto de entrada e `bin/run` inicia o game a partir de qualquer diretório.

## Comandos

```bash
bundle install
bin/run
```

Use sempre o bundle do projeto. Mantenha caminhos de assets relativos à raiz.

## Validação

Execute antes de concluir mudanças:

```bash
bundle check
bundle exec ruby -c main.rb
bash -n bin/run
bundle exec ruby -e "require 'ruby2d'; puts Gem.loaded_specs.fetch('ruby2d').version"
```

Se as dependências mudarem, execute `bundle install` e inclua o `Gemfile.lock` atualizado. Ainda não há suíte de testes automatizados.

## Teste visual

Mudanças em renderização, janela, input, áudio ou fluxo exigem executar `bin/run` e verificar:

- ausência de erros no terminal;
- janela de `640x480`, título `Hello World`, fundo azul-marinho e texto branco `Hello World!` no estado atual;
- interações e estados afetados pela mudança;
- encerramento normal do processo ao fechar a janela.

Quando a fidelidade visual importar, prefira uma captura gerada pelo próprio Ruby2D; capturas de janela do macOS podem não registrar corretamente o framebuffer SDL. Se não houver interface gráfica, informe que o teste visual não foi realizado.
