# <img src="mascote.svg" width="36" alt=""> PapoiUI

Biblioteca de interface em Luau para Roblox. A janela usa uma barra lateral no PC e abas horizontais quando falta espaço. A cabeça do mascote é desenhada em Luau e acompanha a janela quando ela é minimizada.

## Teste no Roblox Studio

1. Baixe [Papoi.rbxmx](Papoi.rbxmx) pelo botão **Download raw file**.
2. Importe o modelo em `StarterPlayer > StarterPlayerScripts`.
3. Inicie o teste com **Play**. A pasta `Papoi` contém o módulo e o exemplo prontos para uso.

Para usar só a biblioteca, copie [PapoiUI.lua](PapoiUI.lua) para um `ModuleScript` chamado `PapoiUI`. Coloque um `LocalScript` ao lado dele em `StarterPlayerScripts`.

## Exemplo mínimo

```lua
local Papoi = require(script.Parent:WaitForChild("PapoiUI"))
local ui = Papoi.new({title = "papoi.lol", theme = "Papoi"})
local home = ui:Tab("Início", "home")
local window = home:group("Janela")

window:toggle("Reduzir movimento", function()
    return ui.ReducedMotion
end, function(value)
    ui:SetReducedMotion(value)
end)

home:performance()
```

O [exemplo completo](Exemplo.client.lua) inclui perfil, gráficos de FPS e ping, temas e controle de escala. As medições pausam quando a aba fica oculta. O ping aparece como um traço quando não há leitura.

## Personalização

- `ui:SetTheme("Mar")` aplica um dos temas disponíveis. As opções são `Papoi`, `Claro`, `Carvao`, `Mar`, `Areia` e `Sakura`.
- `ui:SetScale(1)` restaura a escala automática.
- `ui:SetVisible(false)` minimiza a janela e mantém o botão de retorno.
- `ui:Destroy()` encerra as conexões e remove a janela.
- A opção `mascotImage` de `Papoi.new` aceita uma imagem do Roblox. Se omitida, a biblioteca usa o mascote embutido. O [SVG](mascote.svg) serve como referência visual.

## Notificações

Use `ui:Notify("Ajustes salvos", "O tema foi atualizado.", "ok")`. O terceiro argumento aceita `ok`, `warn`, `err` ou `idle`. A mensagem pode ser vazia.

As notificações respeitam a opção de reduzir movimento. Para ajustar o áudio, passe `toastVolume` entre 0 e 1 em `Papoi.new`. Use `toastSound = false` para silenciar ou informe um ID de áudio no formato `rbxassetid://123456`.

## Créditos

Alguns controles adaptam código da [LinoriaLib](https://github.com/violin-suzutsuki/LinoriaLib). O aviso de licença MIT original está no início de [PapoiUI.lua](PapoiUI.lua).
