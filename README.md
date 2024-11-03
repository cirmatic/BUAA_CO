用python语言写了一个数据生成器，支持add，sub，lui，ori，beq，bne，j，jal，jr，lb，lbu，sb，bgtz指令的生成。其中为了防止死循环，beq和j只生成了向后跳转的部分。

script脚本用于批量执行数据生成、ISE仿真、MIPS运行以及结果对拍命令。将脚本中各个文件的路径指定好后通过bash ./script运行，就会在控制台输出ISE仿真和MIPS运行的不同之处。

这个脚本还很不成熟，之后会继续改进。比如ISE仿真导出的结果和Mars运行的结果会差一个回车。而且报错输出确实不太清晰