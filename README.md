# cpp_workspace

面向 VSCode Remote WSL 的简洁 C++ 工作区模板。

## 目标

- `apps/*.cpp` 中的每个单文件程序都会自动成为一个可执行文件
- 用 Conan 2 生成 CMake toolchain，构建器固定为 Ninja
- 在 VSCode 里直接用任务构建、运行、调试
- 新程序只需要执行一次 `new-app`，或者自己新建 `apps/<name>.cpp`

## 当前环境

- Conan: 2.27.0
- CMake: 3.31.10
- Ninja: 1.10.1
- 系统默认 `gcc/g++`: 11.4.0
- 项目固定使用 `gcc-12/g++-12`: 12.3.0

> 注意：你的系统装了 GCC 12，但默认 `gcc/g++` 仍然指向 11。这个模板已经在项目里固定切到 GCC 12。

## 目录结构

```text
.
├── apps/                # 每个 .cpp 都会变成一个独立可执行程序
├── include/             # 需要时放公共头文件
├── scripts/             # 配置、构建、运行、创建新程序
├── .vscode/             # VSCode 任务与调试配置
├── CMakeLists.txt
└── conanfile.py
```

## 命令行工作流

```bash
./scripts/configure.sh Debug
./scripts/new_app.sh demo
./scripts/run.sh demo Debug
./scripts/run.sh demo Release
```

首次使用建议先执行一次 `configure.sh`。之后普通改代码和新增 `apps/*.cpp`，直接 `build.sh` 或 `run.sh` 就可以，CMake 会做增量构建。

## 编译器固定策略

项目通过仓库内的 Conan profile 固定使用：

- `/usr/bin/gcc-12`
- `/usr/bin/g++-12`

这样可以避免系统默认 `gcc/g++` 还是 11.4.0 时产生的版本漂移。

## VSCode 工作流

1. 打开命令面板或任务面板
2. 运行 `new-app`
3. 运行 `run-debug` 或按 `F5`
4. 输入程序名，例如 `hello` 或 `demo`

## 以后怎么加三方库

在 `conanfile.py` 里添加依赖，在 `CMakeLists.txt` 里给目标链接即可。例如以后要加 `fmt`，可以在 Conan 配置里声明依赖，再在目标上 `target_link_libraries(...)`。

## OpenCV 放哪里

这个仓库已经以 Conan 2 作为三方库入口，所以 OpenCV 最好也走 Conan，不建议优先做系统级安装。

- 用 Conan 的好处：版本固定、团队一致、CI 好复现、不会和系统里别的 OpenCV 冲突
- 系统安装更适合：临时试验、完全不需要复现、或者你在维护整机级开发环境

当前仓库已经示范接入了 `opencv/4.13.0`，并把不需要的模块关掉，避免把 GUI、视频编解码之类的大依赖一起拉进来。

## OpenCV 示例

```bash
./scripts/run.sh opencv_demo Debug
```

运行后会在项目根目录生成：

- `output/opencv_demo.png`
- `output/opencv_edges.png`
