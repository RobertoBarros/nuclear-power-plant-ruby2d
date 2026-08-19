# Nuclear Power Plant

Projeto Ruby2D gerenciado com Bundler. `main.rb` é o ponto de entrada e `bin/run` inicia o game a partir de qualquer diretório.

## Comandos

```bash
bundle install
bin/run
```

Use sempre o bundle do projeto. Mantenha caminhos de assets relativos à raiz.

## Referência Ruby2D

O bundle inclui a referência da API e exemplos do Ruby2D:

```bash
bundle exec ruby2d agents
bundle exec ruby2d agents <seção>
bundle exec ruby2d agents all | rg -i <termo>
bundle exec ruby2d examples list
bundle exec ruby2d examples source <nome>
```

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

### Teste visual rápido

Depois de qualquer mudança visual, execute:

```bash
bin/visual-test
```

O comando renderiza somente o primeiro frame, salva a captura em
`/tmp/nuclear-power-plant-visual-test.png`, fecha o jogo automaticamente e imprime
esse caminho. Abra a imagem com a ferramenta de visualização de imagens e confira:

- os painéis `BARRAS DE CONTROLE`, `RESFRIAMENTO`, `TEMPERATURA`, `PRESSÃO`, `POTÊNCIA`, `CONSUMO AO LONGO DO DIA` e `HISTÓRICO DE SALDO DIÁRIO` aparecem inteiros, sem recortes ou sobreposições;
- os sliders começam embaixo, com as barras inseridas e o resfriamento desligado, os medidores marcam `20 °C`, `100 bar` e `0 MW`, o display marca `0.000 MWh` e as barras de energia começam zeradas;
- o botão `Sair`, textos, contornos e cores estão legíveis e alinhados.

O teste deve terminar em cerca de um segundo. Ele valida apenas o estado visual
inicial; quando a mudança afetar interação, execute também `bin/run` e exercite o
controle alterado.

Ainda não há suíte de testes automatizados de comportamento.
