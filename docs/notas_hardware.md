# Notas de hardware

## EvoLogics S2CR 18/34 USBL

- Banda de operacao: **18-34 kHz** (o modelo 7/17 usa 7-17 kHz).
- Fonte: [EvoLogics S2C LBL, bandas por modelo](https://swaleocean.co.uk/wp-content/uploads/EvoLogics_S2CR_LBL_a4_WEB-1.pdf)
- Geometria usada na simulacao (**ASSUMIDA**): 4 hidrofones num quadrado de lado 5 cm + 1 central 3 cm acima.

## Perguntas para a EvoLogics

1. O modo SDM da acesso a **dados brutos por hidrofone**? A que taxa de amostragem e com que resolucao de ADC?
2. Os canais estao sincronizados entre si? Com que precisao?
3. Qual e a geometria exacta (raio do quadrado, altura do central)?
4. Qual e a resposta em frequencia dos transdutores fora de 18-34 kHz?
5. Se so houver DOA processado, nao e possivel fazer beamforming proprio.

## Limitacao para maquinas

A maior parte da energia de maquinas fica abaixo de 10 kHz. Para harmonicas de rotacao seria preciso um hidrofone de baixa frequencia adicional.
