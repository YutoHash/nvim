# Guide debug (DAP) pour Java / Kotlin

Ce guide explique comment debugger du Java et du Kotlin avec cette configuration
Neovim, de maniere proche d'IntelliJ IDEA.

## Architecture DAP

```
Neovim + nvim-dap  <--DAP-->  Debug Adapter  <--JDWP/JVM-->  Ton programme
            |
            v
      nvim-dap-ui (interface)
```

- **nvim-dap** : moteur du protocole DAP dans Neovim.
- **Debug Adapter** : pont entre DAP et la JVM. Differe selon le langage :
  - Java : `jdtls` + `java-debug` (Microsoft)
  - Kotlin : `kotlin-debug-adapter` (fwcd)
- **nvim-dap-ui** : fenetres Scopes, Watches, Stacks, Breakpoints, REPL, Console.

## Prerequis installes

Ces adapters ont ete installes automatiquement :

- `~/.local/share/nvim/dap-adapters/kotlin-debug-adapter/`
- `~/.local/share/nvim/dap-adapters/java-debug/com.microsoft.java.debug.plugin-0.53.1.jar`
- Wrapper : `~/.local/bin/kotlin-debug-adapter`

Assure-toi aussi que `jdtls` est installe (par exemple via Homebrew) :

```bash
brew install jdtls
```

## Raccourcis debug

| Touche | Action |
|--------|--------|
| `<F5>` | Lancer / continuer le debug |
| `<F9>` | Poser / retirer un point d'arret |
| `<F10>` | Step over |
| `<F11>` | Step into |
| `<F12>` | Step out |
| `<leader>db` | Point d'arret |
| `<leader>dB` | Point d'arret conditionnel |
| `<leader>dL` | Log point |
| `<leader>de` | Evaluer une expression |
| `<leader>dv` | Evaluer la selection |
| `<leader>dr` | Ouvrir le REPL |
| `<leader>dS` | Lancer un jar en ecoute JDWP et attacher |
| `<leader>du` | Afficher / masquer l'interface DAP |
| `<leader>dU` | Reinitialiser le layout DAP |
| `<leader>dq` | Quitter la session debug |
| `<leader>dC` | Effacer tous les points d'arret |

## Interface nvim-dap-ui

L'interface s'ouvre automatiquement quand une session demarre et se ferme
quand elle termine. Le layout est organise comme dans IntelliJ :

- **Gauche (30%)** : Variables (`scopes`), Expressions (`watches`), Pile
  d'appel (`stacks`)
- **Droite (20%)** : Points d'arret (`breakpoints`)
- **Bas (25%)** : REPL et Console

## 1. Debugger du Kotlin

### Lancer directement le fichier courant

1. Ouvre un fichier Kotlin contenant une `fun main()`.
2. Pose un point d'arret avec `<F9>`.
3. Appuie sur `<F5>`.
4. Choisis `Debug Kotlin (current file)`.

Le `kotlin-debug-adapter` compile le projet Gradle et lance la classe principale.

### Attacher a un processus Kotlin existant

Demarre ton application avec l'agent JDWP :

```bash
./gradlew run --debug-jvm
```

Puis dans Neovim :

1. `<F5>`
2. Choisis `Attach Kotlin JDWP (port 5005)`.

Le champ `projectRoot` est resolu automatiquement a partir de la racine du
projet detectee par le module LSP (ou du repertoire courant si le LSP n'est pas
encore pret).

## Lancer un jar en ecoute JDWP et attacher automatiquement

Ce mode est l'equivalent de "Run > Debug" dans IntelliJ : tu demarres une
application JVM avec l'agent JDWP en ecoute, et Neovim s'y connecte
automatiquement. Cela fonctionne pour les jars Java et Kotlin.

### Commande manuelle

```bash
java -agentlib:jdwp=transport=dt_socket,server=y,suspend=y,address=5005 -jar monapp.jar
```

Puis dans Neovim :

1. Ouvre un fichier Java ou Kotlin.
2. `<F5>`
3. Choisis `Attach JDWP (port 5005)` (Java) ou `Attach Kotlin JDWP (port 5005)`.

### Mode automatique avec `<leader>dS`

1. Ouvre un fichier Java ou Kotlin.
2. Pose un point d'arret avec `<F9>`.
3. Appuie sur `<leader>dS`.
4. Indique le chemin du jar.
5. Indique les arguments eventuels (ou laisse vide).
6. Choisis le port JDWP (defaut 5005).
7. Choisis si la JVM doit attendre le debugger au demarrage (`y` par defaut).

Neovim demarre la JVM en arriere-plan, attend que le port soit ouvert, puis
lance automatiquement la session de debug.

## 2. Debugger du Java

### Attacher a un processus Java / Spring Boot

C'est la methode la plus fiable avec la configuration actuelle. Demarre ton
application JVM avec l'agent JDWP :

**Gradle :**

```bash
./gradlew bootRun --debug-jvm
```

**Maven :**

```bash
./mvnw spring-boot:run -Dspring-boot.run.jvmArguments="-agentlib:jdwp=transport=dt_socket,server=y,suspend=y,address=*:5005"
```

**Java direct :**

```bash
java -agentlib:jdwp=transport=dt_socket,server=y,suspend=y,address=5005 -jar monapp.jar
```

Puis dans Neovim :

1. Ouvre un fichier Java.
2. Pose un point d'arret avec `<F9>`.
3. Appuie sur `<F5>`.
4. Choisis `Attach JDWP (port 5005)`.

### Lancer directement un fichier Java

La configuration `Launch Current File (jdtls + java-debug)` est presente mais
necessite que `jdtls` soit demarre avec le bundle `java-debug` dans le
classpath. Si tu as besoin de cette fonctionnalite, voir la section avancee
ci-dessous.

## 3. Utilisation du REPL et des expressions

- **REPL** : `<leader>dr` ou le panneau `repl` en bas. Permet d'executer du
code dans le contexte du point d'arret.
- **Evaluer une expression** : `<leader>de`, tape l'expression (ex: `user.name`).
- **Evaluer la selection** : selectionne du code en mode visuel, puis
`<leader>dv`.

## 4. Points d'arret avances

### Conditionnel

`<leader>dB`, tape une condition (ex: `i > 10`). Le debug ne s'arrete que si la
condition est vraie.

### Log point

`<leader>dL`, tape un message (ex: `valeur de i = {i}`). Le programme ne
s'arrete pas mais affiche le message dans la console DAP.

## 5. Resolution des problemes

### "kotlin-debug-adapter not found"

Verifie le wrapper :

```bash
which kotlin-debug-adapter
cat ~/.local/bin/kotlin-debug-adapter
```

### "Sent attach to debug adapter without the required argument 'projectRoot'"

Cette erreur signifie que `projectRoot` n'etait pas resolu. La configuration
actuelle passe `projectRoot` sous forme de fonction qui retourne la racine du
projet detectee. Si l'erreur persiste, verifie que le LSP a bien determine une
racine (`:LspInfo`) ou ouvre le fichier a la racine du projet.

### "jdtls not found"

Installe-le :

```bash
brew install jdtls
```

### Le debug Java ne se lance pas

Pour le moment, seul l'attachement JDWP est pleinement supporte sans script
supplementaire. Utilise la methode d'attachement decrite plus haut.

### L'interface ne s'ouvre pas

Verifie que `nvim-dap-ui` est installe :

```vim
:lua print(pcall(require, "dapui"))
```

Puis ouvre-la manuellement avec `<leader>du`.

## 6. Avance : lancer Java avec jdtls + java-debug

Si tu veux lancer un fichier Java directement (sans attachement JDWP), il faut
demarrer `jdtls` avec le jar `java-debug` dans son classpath. Une approche est
de creer un script wrapper personnalise. Exemple non fourni par defaut car
l'attachement JDWP couvre la plupart des usages (Spring Boot, Micronaut, etc.).
