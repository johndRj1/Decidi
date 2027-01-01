# Decidi — Menos dúvida, mais decisão.

App Android, 100% offline.

## Estado
**Ainda não compilado nem testado** (o ambiente de criação não tinha Flutter). A primeira execução do GitHub Actions é o primeiro teste real.

## Gerar o APK sem computador
1. Crie um repositório no GitHub (marque "Add a README").
   Pelo celular, no navegador: Code > Codespaces > Create codespace, envie o `decidi.zip` para o editor e rode no terminal:
   `unzip -o decidi.zip && rm decidi.zip && git add -A && git commit -m "Decidi MVP" && git push`
   No computador: descompacte e envie todo o conteúdo, inclusive a pasta oculta `.github`.
2. Abra a aba **Actions** e aguarde "Testar e gerar APK".
3. Baixe o artefato `decidi-apk`, descompacte e instale (permita fontes desconhecidas).

O APK usa assinatura de teste, que muda a cada execução: para instalar uma versão nova, pode ser preciso desinstalar a anterior (apaga o histórico). Configure uma chave própria antes de distribuir.

## Rodar no computador
    flutter create --platforms=android --org br.com.decidi --project-name decidi .
    flutter pub get
    flutter test
    flutter run

## Publicação
Crie uma keystore e configure a assinatura (https://docs.flutter.dev/deployment/android), depois rode `flutter build appbundle`. A Play Store exige conta de desenvolvedor paga.

## Pendências
- Categorias personalizadas, ícone próprio e revisão dos textos de privacidade e termos (rascunhos).
- Depois: conta e sincronização, compartilhamento, PDF, decisões em grupo.
