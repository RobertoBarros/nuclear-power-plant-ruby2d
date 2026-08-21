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

## Dependências da simulação

O fluxo causal principal é:

```text
sliders ─> operador ─> rods ─┐
            ↑                ├─> velocidade da temperatura ─> temperatura ─┐
radiação ───┘   resfriamento ┘                                             ├─> pressão ─> potência
                 resfriamento ─────────────────────────────────────────────┘      ↑          │
demanda ─────────────────────────────> consumo de pressão ────────────────────────┘          │
demanda ───────────────────────────────────────────> potência disponível                     │
potência ───────────────────────────────────────────> consumo de pressão ─────────────────────┘
alívio de pressão <──────────────── pressão
      └─> radiação
```

Todos os valores físicos pertencem a `Components::Reactor`. Os mostradores apenas
animam esses valores com atraso visual adicional.

### Rods, resfriamento e temperatura

- `control_rods_withdrawn` e `cooling_power` variam de `0.0` a `1.0`.
  Rods totalmente inseridos valem `0.0`; totalmente retirados, `1.0`.
- A velocidade térmica desejada é
  `75 * rods - 90 * resfriamento - resfriamento_passivo`.
  O resfriamento passivo vale `18` somente quando os rods estão totalmente
  inseridos; com qualquer retirada positiva ele vale zero.
- `temperature_rate` não muda instantaneamente. Ela se aproxima da velocidade
  desejada com aceleração `1.5` ao aquecer e `4.0` ao resfriar. A temperatura é
  a integral dessa velocidade e fica limitada entre `20 °C` e `1000 °C`.
- Por causa dessa inércia, inserir rods ou aumentar o resfriamento pode não
  inverter imediatamente uma temperatura que ainda está subindo.

### Temperatura, resfriamento e pressão

Considere:

```text
temperature_ratio = (temperature - 20) / 980
thermal_pressure   = 300 * temperature_ratio^1.35
cooling_pressure   = 80 * cooling_power^1.5
target_pressure    = clamp(thermal_pressure - cooling_pressure, 0, 300)
```

- A pressão física continua limitada a `0..200 bar`. A força térmica pode chegar
  a `300` para ampliar a influência das temperaturas elevadas, compensar perdas
  e levar o mostrador a `200 bar`.
- Temperatura e pressão não têm relação linear: dobrar a temperatura normalizada
  não dobra a pressão térmica. O resfriamento também usa uma curva não linear e
  tem influência direta moderada na pressão, além de reduzir a temperatura.
- A pressão tem velocidade própria. Sua aceleração recebe a força
  `(target_pressure - pressure) * 3`, perde `pressure_rate * 3.5` por
  amortecimento e perde ainda o consumo da demanda e da potência. Portanto, uma
  pressão que já sobe ou desce demora a inverter o movimento.

### Demanda e consumo de pressão

Considere `demand_ratio = demand / 100`, `power_ratio = power / 100` e
`pressure_ratio = pressure / 200`, todos limitados à faixa válida. O consumo é:

```text
pressure_consumption = (
  30 * demand_ratio^1.4 +
  15 * power_ratio^1.25
) * pressure_ratio^0.5
```

- Demanda alta consome mais pressão, mesmo antes de considerar a potência.
- Potência alta também dificulta a recuperação da pressão pela temperatura.
- O fator `pressure_ratio^0.5` impede o gerador de consumir pressão inexistente.
  Em `0 bar`, o consumo é zero e uma temperatura acima do ambiente pode voltar a
  formar pressão.
- A curva de demanda dura `180` segundos por dia, representa `24` horas e varia
  normalmente entre `20` e `90 MW`. `DemandChart` interpola suavemente amostras
  base com variação aleatória de até `±7 MW`.

### Pressão, demanda e potência

O mostrador representa a potência restante/disponível sob a carga atual:

```text
pressure_capacity = 130 * pressure_ratio^0.65
remaining_capacity = 1 - demand_ratio^1.15
target_power = pressure_capacity * remaining_capacity
```

- A pressão produz `30%` mais capacidade elétrica antes da aplicação da demanda.
  A potência física continua limitada a `100 MW`.
- Sem pressão, a potência-alvo é zero e a potência não pode continuar subindo.
- Com pressão constante, aumentar a demanda reduz a potência disponível; reduzir
  a demanda permite sua recuperação.
- Com demanda constante, aumentar a pressão aumenta a capacidade disponível.
- A potência também possui velocidade própria. Ela acelera em direção ao alvo
  com resposta `10`, amortecimento `6` e uma resposta à pressão entre `0.2` e
  `1.0`. Mudanças de pressão ou demanda não movem o ponteiro instantaneamente.
- `EnergyBalanceDisplay` usa essa potência como produção e compara sua energia
  acumulada com a energia exigida pela demanda ao longo do dia. As duas barras
  usam como escala a energia total prevista pela curva do dia, fazendo a barra
  `NECESSÁRIO` chegar a `100%` ao final das `24` horas simuladas.

### Alívio de pressão e recuperação

- Enquanto `PressureReleaseButton` estiver pressionado, a válvula remove
  `120 bar/s` diretamente. Sem `mouse_held`, a válvula fecha automaticamente.
- Ao fechar a válvula, `pressure_rate` é zerada e a força positiva de recuperação
  térmica volta gradualmente à taxa `0.15/s`; são cerca de `6.7` segundos para
  recuperar toda a força. Isso impede uma subida abrupta logo após o alívio.
- O alívio não altera diretamente temperatura, demanda ou potência. Esses valores
  continuam afetando a recuperação pelas dependências descritas acima.

### Radiação e operador

- Cada `1 bar` efetivamente removido pela válvula acrescenta `0.5 mSv` à
  `radiation`. A radiação não diminui, não reinicia entre dias e pode ultrapassar
  os `100 mSv` exibidos pela escala do gauge.
- Os sliders definem alvos. `Components::Operator` aplica somente um controle por
  vez, na ordem recebida; arrastes repetidos atualizam o comando existente.
- O tempo para percorrer toda a faixa de um controle é
  `1 + 9 * clamp(radiation / 100, 0, 1)` segundos. O atraso máximo permanece em
  `10` segundos mesmo quando a radiação ultrapassa `100 mSv`.
- O knob mostra o alvo pedido pelo usuário e a linha branca mostra o valor físico
  já aplicado ao `Reactor`. O alívio de pressão continua imediato e não passa
  pela fila do operador.

### Inércia visual dos mostradores

- Temperatura, pressão, potência e radiação mantêm um valor visual separado do
  valor físico. `InertialValue` aplica aceleração e amortecimento ao ponteiro.
- Temperatura, potência e radiação usam resposta `24` e amortecimento `10`.
  Pressão usa resposta `60` e amortecimento `16`, portanto seu mostrador reage
  mais rápido.
- O ponteiro de radiação satura em `100 mSv`, mas o texto continua exibindo o
  valor físico acumulado quando ele ultrapassa o fim da escala.
- Não remova essa camada ao ajustar a física: `Reactor` define o valor-alvo real e
  cada mostrador chama `update(delta_time)` para animar a aproximação.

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

- os painéis `DIA ATUAL`, `ALEX`, `RADIAÇÃO`, `BARRAS DE CONTROLE`, `RESFRIAMENTO`, `TEMPERATURA`, `PRESSÃO`, `POTÊNCIA` e `CONSUMO AO LONGO DO DIA` aparecem inteiros, sem recortes ou sobreposições;
- o placar começa em `DIA 1`, os sliders começam embaixo, com as barras inseridas e o resfriamento desligado, os medidores marcam `20 °C`, `0 bar` e `0 MW`, e as barras de energia começam zeradas;
- Alex começa `PRONTO`, com resposta `1.0x`, e a radiação começa em `0 mSv`;
- os botões `SEGURE: ALÍVIO DE PRESSÃO` e `Sair`, textos, contornos e cores estão legíveis e alinhados.

O teste deve terminar em cerca de um segundo. Ele valida apenas o estado visual
inicial; quando a mudança afetar interação, execute também `bin/run` e exercite o
controle alterado.

Ainda não há suíte de testes automatizados de comportamento.
