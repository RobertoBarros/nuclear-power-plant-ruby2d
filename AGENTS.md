# Nuclear Power Plant

Projeto Ruby2D gerenciado com Bundler. `main.rb` é o ponto de entrada e `bin/run` inicia o game a partir de qualquer diretório.

## Comandos

```bash
bundle install
bin/run
```

Use sempre o bundle do projeto. Mantenha caminhos de assets relativos à raiz.

## Componentes

Trate cada elemento visual ou interativo do game como um componente. Coloque cada componente em seu próprio arquivo dentro de `components/` e mantenha `main.rb` restrito à configuração da janela e à composição desses componentes.

## Validação

Execute antes de concluir mudanças:

```bash
bundle check
bundle exec ruby -c main.rb
bash -n bin/run
bundle exec ruby -e "require 'ruby2d'; puts Gem.loaded_specs.fetch('ruby2d').version"
```

Se as dependências mudarem, execute `bundle install` e inclua o `Gemfile.lock` atualizado. Ainda não há suíte de testes automatizados.
