# Alpha 0.2 — leitura de dados e auditoria AOT

Alpha 0.1: instalação via AltStore e teste Metal de 256 bytes confirmados pelo usuário em iPhone 13 / Apple A15 / iOS 27.2.1 / 3661 MiB de memória física. Não representa memória disponível para o processo.

Alpha 0.2: seletor de pasta com acesso de segurança, leitura limitada de cabeçalhos SELF e param.sfo, parser PSF com testes de limites. Não copia, modifica, descriptografa nem executa arquivos. A presença de cabeçalhos e metadados não comprova integridade nem compatibilidade. IDs CUSA01623/01715 são referências upstream, não lista completa. Nenhum dado pessoal é enviado.

## Bloqueios reais do runtime

Fonte: [scripts/aot_local.py](https://github.com/erickmendes22/gow3_android_daedalus_fork/blob/ab63209f53442e7e7f025fd09d06198e0c46e102/scripts/aot_local.py) e [src/ub2_aot_host.h](https://github.com/erickmendes22/gow3_android_daedalus_fork/blob/ab63209f53442e7e7f025fd09d06198e0c46e102/src/ub2_aot_host.h).
- O preparador espera SELF legíveis e módulos; produz boot-linked.bin, eboot.elf e content.bin. O compilador AOT verifica ELF ET_DYN AArch64, ABI 2 e ausência de unidades não suportadas.
- O iOS usa Mach-O e ABI Darwin; não carrega libgow3aot.so Android. Além disso, código novo gerado localmente está sujeito à assinatura e às restrições de execução de código. AOT não resolve isso por si só.
- A interface Android usa Bionic, AHardwareBuffer e processos filhos. Substituir por armazenamento/superfície e integração nativa iOS; não copiar APIs Linux indiscriminadamente.
- Investigar compilação Mach-O antecipada e assinatura legítima de código do usuário ou interpretação sem JIT. Nenhuma solução foi demonstrada. Não publicar binários derivados do jogo.
- Vulkan via MoltenVK é candidato; verificar extensões e capacidades exigidas pelo renderer. Metal blit básico não demonstra compatibilidade Vulkan.
- Sem execução de jogo, sem FPS medido, sem promessa de desempenho. Próximo marco: teste de Vulkan real e auditoria do compilador AOT/ABI.
