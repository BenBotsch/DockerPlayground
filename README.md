<div align="center">

# Docker Playground

**A C++20 build with Conan and OpenCV in Linux and Windows containers.**

[![CI](https://github.com/BenBotsch/DockerPlayground/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/BenBotsch/DockerPlayground/actions/workflows/ci.yml)
![C++ 20](https://img.shields.io/badge/C%2B%2B-20-00599c?logo=cplusplus&logoColor=white)
![CMake 3.25+](https://img.shields.io/badge/CMake-3.25%2B-064f8c?logo=cmake&logoColor=white)
![Conan 2](https://img.shields.io/badge/Conan-2-6699cb?logo=conan&logoColor=white)
![OpenCV 4.12](https://img.shields.io/badge/OpenCV-4.12-5c3ee8?logo=opencv&logoColor=white)
![Catch2 3.11](https://img.shields.io/badge/Catch2-3.11-6f42c1)
![Docker Linux | Windows](https://img.shields.io/badge/Docker-Linux%20%7C%20Windows-2496ed?logo=docker&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[ConanPlayground](https://github.com/BenBotsch/ConanPlayground) · [Portfolio](https://portfolio.bennybotsch.workers.dev/en/)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/banner-dark.svg">
  <img src="docs/readme/banner.svg" alt="Five steps: build the image with a GCC or MSVC toolchain, resolve OpenCV and Catch2, configure with CMake presets, build the library and the demo app, test with Catch2 and CTest.">
</picture>

</div>

A C++20 template with CMake, Conan 2, OpenCV and Catch2. It builds and tests in Docker, so the host
needs no local toolchain. There is one image for Linux and one for Windows. On Linux,
Conan keeps the dependencies in a volume for fast reruns. The Windows build currently fails, see
[Limits](#limits).

[ConanPlayground](https://github.com/BenBotsch/ConanPlayground) shows how to build and upload own
Conan packages.

## Contents

- [Overview](#overview)
- [How it works](#how-it-works)
- [Installation](#installation)
- [Usage](#usage)
  - [Linux image](#linux-image) · [Windows image](#windows-image) · [Your own code](#your-own-code)
- [Results](#results)
- [Limits](#limits)
- [Project layout](#project-layout)
- [License](#license)

## Overview

| Part | What you get |
|---|---|
| Linux image | Ubuntu 24.04 with GCC, for daily development, CI and fast iteration on any host |
| Windows image | Windows Server Core with the Visual Studio Build Tools, for native MSVC binaries |
| Example code | A small OpenCV library, a demo program and Catch2 tests |
| Compose files | `test` for one full run and `shell` for interactive work |

## How it works

```mermaid
flowchart LR
    source["Source code<br/>mounted into the container"] --> install
    subgraph container["Linux or Windows container"]
        install["conan install"] --> configure["cmake --preset<br/>conan-release"]
        configure --> build["Build<br/>library and demo"]
        build --> test["ctest<br/>Catch2"]
    end
    cache[("Conan cache<br/>Docker volume")] <--> install
```

The image holds only the toolchain. Conan installs OpenCV and Catch2 at the first run. On Linux it
keeps them in a Docker volume, so later runs skip that step. The same recipe `conanfile.py` serves both
platforms.

## Installation

You need Git and Docker Desktop. On a Windows host, Docker Desktop needs WSL 2 and must switch
between Linux and Windows containers, because it cannot run both at the same time.

```bash
git clone https://github.com/BenBotsch/DockerPlayground.git
cd DockerPlayground
docker compose -f docker-compose.linux.yml build
```

## Usage

### Linux image

The Linux image serves daily development, CI and fast iteration. It runs on any host.

```bash
docker compose -f docker-compose.linux.yml build          # build the image
docker compose -f docker-compose.linux.yml run --rm test  # install dependencies, build and run all tests
docker compose -f docker-compose.linux.yml run --rm shell # interactive shell
```

Inside the shell the presets work as usual.

```bash
cmake --preset conan-release
cmake --build --preset conan-release
ctest --preset conan-release
```

### Windows image

The Windows image builds and tests native binaries with MSVC. Docker Desktop must run in Windows container mode.

```bash
docker compose -f docker-compose.windows.yml build
docker compose -f docker-compose.windows.yml run --rm test
```

### Your own code

1. Put headers under `include/`, sources under `src/` and programs under `apps/`, and list them in
   `CMakeLists.txt`.
2. Add libraries to `requires` in `conanfile.py`.
3. Add tests under `tests/`, list new files in `tests/CMakeLists.txt` and run the `test` service
   again.

## Results

CI builds the image and runs the `test` service. In the
[run of 24 December 2026](https://github.com/BenBotsch/DockerPlayground/actions/runs/51678288244)
GCC 13.3.0 built the project in the Linux container and both tests passed.

| Test | What it checks |
|---|---|
| `checkerboard has expected number of white pixels` | The generated image has the right share of white |
| `checkerboard bigger blocks still sane` | The same with larger blocks |

The first run takes long, because Conan compiles OpenCV. The Linux job took about 25 minutes in total.

## Limits

- The Windows image builds, but the project does not build in it at the moment. Conan stops, because
  `openexr/3.5.5` needs C++17 and the detected profile uses C++14. `scripts/ci-windows.cmd` does not
  pass this error on, so the Windows job in CI is green anyway.
- The Windows compose file mounts the Conan volume in the folder of `ContainerUser`, but the container
  runs as `ContainerAdministrator`. Conan packages are therefore not kept between runs there.
- The compiler comes from the packages of Ubuntu 24.04, its patch version is not pinned.

## Project layout

```text
include/, src/   library myproj with OpenCV
apps/            demo program
tests/           Catch2 tests
cmake/           compiler options
docker/          Dockerfiles for Linux and Windows
scripts/         the steps that run inside the containers
conanfile.py     dependencies
docker-compose.linux.yml, docker-compose.windows.yml
```

## License

MIT, see [LICENSE](LICENSE).
