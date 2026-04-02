from conan import ConanFile
from conan.tools.cmake import CMakeDeps, CMakeToolchain, cmake_layout


class CppWorkspaceConan(ConanFile):
    name = "cpp_workspace"
    version = "0.1.0"
    package_type = "application"

    settings = "os", "compiler", "build_type", "arch"
    default_options = {
    }

    def layout(self) -> None:
        cmake_layout(self)

    def requirements(self) -> None:
        self.requires("opencv/4.13.0")

    def generate(self) -> None:
        deps = CMakeDeps(self)
        deps.generate()

        toolchain = CMakeToolchain(self)
        toolchain.cache_variables["CMAKE_EXPORT_COMPILE_COMMANDS"] = True
        toolchain.generate()
