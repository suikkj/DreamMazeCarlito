# DreamMaze: Carlito — contrato de design

> **OBSOLETO (v1) — ver `UI-ART-DIRECTION.md` e `MECANICAS-v2.md`.** Este contrato dizia “sem asset de terceiros” e “menu/pausa: fita/VCR OSD”; a v2 permite uso privado e separa Title (menu principal) do desktop (menu in-game).

> Documento curto que precede o update “Fita 04”. Toda decisão de UI, áudio e conteúdo deve poder ser justificada por um dos pilares abaixo.

## Pilares

| Pilar | Prioriza | Sacrifica |
|---|---|---|
| **O labirinto é o antagonista** | Rotas, orientação, silêncio e tensão espacial | Combate, mapa onipresente, linearidade |
| **A câmera é a interface** | REC, bateria, timecode, NV, foco e fita | Conveniência de HUD moderno, visibilidade fácil |
| **As salas são cofres** | Porta → registro → resposta → consequência | Exploração aberta, arenas de combate |
| **O som chega antes da imagem** | Passos, respiração, metal e distância | Trilha constante, jumpscare como único recurso |
| **A fita é a prova** | Arquivo, etiqueta, documento e erro | Estética limpa, marcadores de objetivo, power fantasy |

## Loop

```
ORIENTAR → ESCOLHER → ENTRAR → INTERPRETAR → VOLTAR → REPETIR
```

O loop só fecha quando a resposta muda o estado do labirinto/ameaça, não apenas o save.

## Schema de sala

```json
{
  "id": "RAM-019",
  "room": 0,
  "title": "Arquivo Morto",
  "question_id": "RAM-019",
  "evidence": ["registro", "foto", "carimbo"],
  "answer": ["5", "cinco"],
  "reward": "ficha",
  "threat_delta": 0.0,
  "music_state": "safe",
  "safe_room": true
}
```

As oito salas atuais serão migradas para esse schema antes de receberem puzzles de múltiplas etapas.

## Contrato de eventos

- `battery_changed(ratio)`
- `night_vision_changed(on)`
- `threat_changed(value)`
- `room_entered(title, id)`
- `terminal_opened/closed`
- `record_solved(id)`
- `prompt_changed(text)`
- `subtitle_requested(text, seconds)`
- `death/rewind`

HUD e áudio escutam; não pollam o player nem a criatura.

## Regras de material

- HUD: viewfinder de camcorder, sem painéis.
- Terminal: CRT 4:3 dentro do mundo, 80 colunas.
- Menu/pausa: fita/VCR OSD, lista simples, opções legíveis.
- Notas/ficha: papel, typewriter, zoom.

## Limites

- Sem asset de terceiros.
- Sem lanterna; `F` é NV.
- Sem combate.
- Nenhuma opção de acessibilidade escondida atrás de puzzle.
