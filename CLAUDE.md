# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**upskil-ai** is an early-stage Java application (AI-powered upskilling platform). The project is set up as an IntelliJ IDEA Java module with a single entry point at `src/Main.java`.

## Build & Run

This project uses no build tool (Maven/Gradle) yet — it is a bare IntelliJ IDEA Java module.

**Compile:**
```bash
javac -d out src/Main.java
```

**Run:**
```bash
java -cp out Main
```

**From IntelliJ IDEA / Android Studio:** Use the Run button or `Shift+F10`.

## Project Structure

- `src/` — Java source files (currently only `Main.java`)
- `upskil-ai.iml` — IntelliJ IDEA module descriptor; defines `src/` as the source root
- `Upskil_AI_PRD.docx` — Product Requirements Document (not tracked by git)

## Architecture Notes

The project is in its initial scaffolding state. As the codebase grows, expect to add:
- A build system (Maven `pom.xml` or Gradle `build.gradle`)
- Package structure under `src/` (e.g. `com.upskil.ai`)
- Dependency management for any AI/LLM SDK integrations
