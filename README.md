# GOW3 Mobile — Alpha 0.2

Projeto experimental independente de compatibilidade para God of War III Remastered. Não afiliado à Sony ou Santa Monica Studio. Nenhum arquivo do jogo é incluído.

## Android
Base de referência: [Daedalus 3.0.0 Bionic](https://github.com/erickmendes22/gow3_android_daedalus_fork/releases/tag/v3.0.0-daedalus-bionic).
[Código-fonte fixado](https://github.com/erickmendes22/gow3_android_daedalus_fork/tree/ab63209f53442e7e7f025fd09d06198e0c46e102), GPL v2 ou posterior. O APK upstream não foi recompilado ou modificado por nós. Sua compilação de release usa artefatos anteriores e uma chave privada; não alegamos reprodução independente.
A base informa suporte a Android 11+, ARM64, Vulkan compatível e idioma português conforme os arquivos do jogo. Utilize uma cópia própria obtida legalmente.

## iOS
A primeira etapa é um aplicativo de diagnóstico UIKit + Metal, sem execução do jogo. O workflow gera um IPA não assinado para instalação com ferramenta de assinatura própria, como AltStore. Não exige JIT. Exibe a GPU e testa uma submissão Metal real. Não contém o runtime de PS4, tradutor AOT, importador ou renderizador do jogo. O teste no iPhone é responsabilidade do usuário; CI verifica somente a compilação.

## Compilar
Abra Actions > iOS Metal Probe > Run workflow, selecione main. Após sucesso, baixe o artifact e extraia o IPA. Não confunda este arquivo com um port jogável.

## Próximas etapas
1. Validar GPU, memória e assinatura em hardware iOS.
2. Auditar o tradutor AOT da base Android: formato ELF, relocations, ABI, TLS, syscalls, restrições de código executável e assinatura no iOS.
3. Avaliar Vulkan via MoltenVK e extensões necessárias antes de integrar o renderizador.
4. Adaptar entrada, áudio e armazenamento; testar com dados legalmente disponíveis.
5. Somente depois de execução comprovada, distribuir o runtime iOS conforme licenças.

Créditos do runtime de referência: erickmendes22 / Daedalus Emulator, zFitness, R-V-L, FelipePrado0, shadPS4 e demais colaboradores conforme README e LICENSE originais. Código de terceiros não foi copiado neste commit.

## Alpha 0.2
[Leitura de arquivos e auditoria AOT](docs/alpha-02.md). O aplicativo agora permite selecionar uma pasta de jogo e verifica cabeçalhos/metadados; ainda não executa o jogo.
