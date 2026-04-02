# Conan 装包教程

这份教程回答一个很实际的问题：

以后你想给这个项目再加一个三方库，能不能像 `pip install xxx` 一样，先在命令行敲命令，再改几处代码，把库真正接进项目里？

可以，但和 Python 的 `pip` 有一个关键区别：

- `pip install` 往往装完就能 `import`
- `conan install` 只是把库准备好，并生成给 CMake 用的依赖信息
- 你还需要在 `CMakeLists.txt` 里链接库
- 在 C++ 代码里要 `#include` 头文件

所以完整流程是：

1. 找包
2. 在 `conanfile.py` 声明依赖
3. 执行 `conan install`，让 Conan 下载/编译依赖
4. 在 `CMakeLists.txt` 里 `find_package(...)` 和 `target_link_libraries(...)`
5. 在 `.cpp` 里 `#include`
6. 编译运行

## 先理解装到了哪里

这个项目用的是 Conan 2。

Conan 不会默认把库装到系统目录，比如：

- `/usr/include`
- `/usr/lib`

它会把包放到本机 Conan 缓存里，通常在：

```bash
~/.conan2/
```

你的项目本身只会保存：

- `conanfile.py` 里的依赖声明
- `build/.../generators/` 里 Conan 生成的 CMake 配置

这也是为什么 Conan 适合项目依赖管理，而不是系统级安装。

## 和 pip 最像的命令行步骤

假设你要装一个包，比如 `fmt`。

### 1. 先查有没有这个包

```bash
conan search "fmt/*" -r=conancenter
```

如果你要找 OpenCV：

```bash
conan search "opencv/*" -r=conancenter
```

这里的 `conancenter` 就类似公共包仓库。

### 2. 选一个版本

比如：

- `fmt/11.2.0`
- `opencv/4.13.0`

### 3. 把依赖写进 `conanfile.py`

例如加 `fmt`：

```python
def requirements(self) -> None:
    self.requires("fmt/11.2.0")
```

如果你已经有别的依赖，就继续往里加：

```python
def requirements(self) -> None:
    self.requires("fmt/11.2.0")
    self.requires("opencv/4.13.0")
```

### 4. 执行项目里的配置脚本

这个项目已经把 Conan 和 CMake 串好了，所以直接跑：

```bash
./scripts/configure.sh Debug
```

它内部会做两件事：

1. `conan install`
2. `cmake -S . -B build/Debug ...`

如果 Conan Center 没有你当前编译器和构建类型对应的现成二进制，它会自动从源码编译，第一次可能会比较慢。

### 5. 在 `CMakeLists.txt` 里接入

通常需要两步：

```cmake
find_package(fmt REQUIRED)
```

然后把库链接到你的目标：

```cmake
target_link_libraries(your_app PRIVATE fmt::fmt)
```

注意：

- Python 是 `import`
- C++ 不是 `import`
- C++ 需要“头文件 + 链接库”两件事都做

### 6. 在代码里包含头文件

比如 `fmt`：

```cpp
#include <fmt/core.h>
```

比如 `OpenCV`：

```cpp
#include <opencv2/core.hpp>
```

### 7. 编译运行

```bash
./scripts/run.sh your_app Debug
```

## 在这个项目里，真正需要改哪些地方

以后你自己加包，通常只改 3 个地方：

1. `conanfile.py`
2. `CMakeLists.txt`
3. `apps/你的程序.cpp`

也就是说，命令行不能完全代替代码改动。

命令行负责：

- 查包
- 下载/编译依赖
- 生成 CMake 依赖信息

代码文件负责：

- 声明项目依赖
- 链接库
- 引头文件并使用 API

## 一个最小例子：安装并使用 fmt

### 第一步：命令行找包

```bash
conan search "fmt/*" -r=conancenter
```

### 第二步：改 `conanfile.py`

```python
from conan import ConanFile
from conan.tools.cmake import CMakeDeps, CMakeToolchain, cmake_layout


class CppWorkspaceConan(ConanFile):
    name = "cpp_workspace"
    version = "0.1.0"
    package_type = "application"

    settings = "os", "compiler", "build_type", "arch"

    def layout(self) -> None:
        cmake_layout(self)

    def requirements(self) -> None:
        self.requires("fmt/11.2.0")

    def generate(self) -> None:
        deps = CMakeDeps(self)
        deps.generate()

        toolchain = CMakeToolchain(self)
        toolchain.cache_variables["CMAKE_EXPORT_COMPILE_COMMANDS"] = True
        toolchain.generate()
```

### 第三步：执行配置

```bash
./scripts/configure.sh Debug
```

### 第四步：改 `CMakeLists.txt`

先加：

```cmake
find_package(fmt REQUIRED)
```

再把目标链接上：

```cmake
target_link_libraries("${app_name}" PRIVATE project_warnings fmt::fmt)
```

如果你不想所有程序都链接 `fmt`，也可以只给某一个目标单独链接。

### 第五步：写代码

```cpp
#include <fmt/core.h>

int main() {
    fmt::print("hello from fmt\n");
    return 0;
}
```

### 第六步：运行

```bash
./scripts/run.sh your_app Debug
```

## 一个最小例子：安装并使用 OpenCV

### 第一步：查版本

```bash
conan search "opencv/*" -r=conancenter
```

### 第二步：改 `conanfile.py`

```python
def requirements(self) -> None:
    self.requires("opencv/4.13.0")
```

如果你只是做基础图像处理，建议再加 `default_options` 裁剪模块，避免第一次编译过重。

常见思路是只保留：

- `core`
- `imgproc`
- `imgcodecs`

先关掉：

- `highgui`
- `videoio`
- `dnn`
- `ffmpeg`
- `qt`
- `gtk`

### 第三步：执行配置

```bash
./scripts/configure.sh Debug
```

### 第四步：改 `CMakeLists.txt`

```cmake
find_package(OpenCV REQUIRED)
target_link_libraries(your_app PRIVATE opencv::opencv)
```

### 第五步：写代码

```cpp
#include <opencv2/core.hpp>
#include <opencv2/imgproc.hpp>
#include <opencv2/imgcodecs.hpp>

int main() {
    cv::Mat image(200, 300, CV_8UC3, cv::Scalar(255, 255, 255));
    cv::circle(image, cv::Point(150, 100), 50, cv::Scalar(0, 0, 255), -1);
    cv::imwrite("demo.png", image);
    return 0;
}
```

### 第六步：运行

```bash
./scripts/run.sh your_app Debug
```

## 常见误区

### 误区 1：`conan install` 之后就能直接用

不行。

你还必须：

- 在 `CMakeLists.txt` 里 `find_package`
- 在目标上 `target_link_libraries`
- 在代码里 `#include`

### 误区 2：Conan 装了包，系统就全局可用了

也不对。

Conan 默认是项目依赖管理，不是系统包管理。

### 误区 3：C++ 的“导入”就等于 `#include`

不完整。

C++ 一般至少需要两件事：

1. `#include` 头文件
2. 链接库

少任何一个都可能失败。

### 误区 4：所有包的 CMake 目标名都一样

不一样。

例如：

- `fmt::fmt`
- `opencv::opencv`

所以最稳的方法是：

1. `find_package(包名 REQUIRED)`
2. 看 Conan 生成的提示
3. 按提示写 `target_link_libraries(...)`

## 你以后自己装包的固定模板

每次都按这个顺序走：

```bash
conan search "包名/*" -r=conancenter
```

然后：

1. 在 `conanfile.py` 里写 `self.requires("包名/版本")`
2. 执行 `./scripts/configure.sh Debug`
3. 在 `CMakeLists.txt` 里写 `find_package(...)`
4. 在目标上写 `target_link_libraries(...)`
5. 在 `.cpp` 里写 `#include`
6. 执行 `./scripts/run.sh 程序名 Debug`

## 一句话总结

你可以像 `pip` 一样先在命令行查包和安装，但在这个 C++ 项目里，“安装成功”不等于“已经能用”。真正接入完成，必须同时满足：

- Conan 里声明依赖
- CMake 里链接依赖
- C++ 代码里包含头文件并调用 API

这样才算装好并导入成功。
