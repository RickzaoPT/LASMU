# LASMU

Projeto de mestrado (cadeira LASMU): sistema de **escuta passiva** do meio ambiente e de **maquinas de mineracao subaquatica** com um USBL EvoLogics S2CR 18/34 USBL e software Software-Defined Modem (SDM) da EvoLogics.

Objetivo atual: simulacao em MATLAB de uma baseline de hidrofones (5 cm) para estimar a direcao de chegada (DOA).

## Estrutura

```
matlab/sim_linear_array.m   # 1a versao: array linear, baseline 5 cm
matlab/sim_usbl_3d.m        # USBL 18/34: 4 hidrofones + 1 central elevado
docs/notas_hardware.md      # banda, SDM e perguntas para a EvoLogics
```

## Limites fisicos (c = 1500 m/s, d = 5 cm)

| Parametro | Valor | Consequencia |
|---|---|---|
| Atraso maximo | d/c = 33 us | Poucas amostras; precisa de interpolacao sub-amostra |
| Limite de aliasing espacial | c/(2d) = 15 kHz | Banda 18-34 kHz fica toda acima: lobulos de ambiguidade |
| Comprimento de onda 18-34 kHz | 8,3 a 4,4 cm | Baseline = 0,6 a 1,1 lambda |

## Suposicoes a confirmar

- **Geometria**: quadrado de lado 5 cm com o hidrofone central a h = 3 cm acima. **Suposicao minha**, confirmar no manual.
- Acesso a dados brutos por canal via SDM (taxa de amostragem, sincronismo, ADC): por confirmar com a EvoLogics.
- A maior parte da energia de maquinas fica abaixo de 10 kHz, fora da banda do 18/34. So se capta a cauda de alta frequencia (cavitacao, corte, rolamentos).

## Proximos passos

1. Comparar geometrias (com/sem hidrofone central, varios h) e medir lobulos secundarios.
2. Monte Carlo em SNR, azimute e elevacao (RMSE do DOA).
3. Ruido realista (Wenz, camarao-pistola).
4. Campo proximo e multipercurso (metodo das imagens).
5. GCC-PHAT nos 10 pares, MVDR e MUSIC.
6. Deteccao e classificacao (LOFAR/DEMON).
