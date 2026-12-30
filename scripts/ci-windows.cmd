@echo off
setlocal

set BUILD_TYPE=Release
set BUILD_DIR=build\windows\%BUILD_TYPE%

conan profile detect --force || exit /b 1

REM openexr, a dependency of OpenCV, needs C++17. The detected MSVC profile uses C++14.
conan install . ^
  --output-folder=%BUILD_DIR% ^
  --build=missing ^
  -s build_type=%BUILD_TYPE% ^
  -s compiler.cppstd=17 || exit /b 1

cmake --preset conan-default || exit /b 1

cmake --build --preset conan-release || exit /b 1

ctest --preset conan-release --output-on-failure || exit /b 1

endlocal
