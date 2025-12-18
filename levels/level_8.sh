#!/bin/bash

#====================================================
# 第8关：环境配置师 - 学习配置 JDK 环境变量
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level8_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建模拟的 JDK 目录结构
    mkdir -p jdk1.8.0_102/bin
    mkdir -p jdk1.8.0_102/lib

    # 创建模拟的 java 和 javac 脚本
    cat > jdk1.8.0_102/bin/java <<'EOF'
#!/bin/bash
echo "java version \"1.8.0_102\""
echo "Java(TM) SE Runtime Environment (build 1.8.0_102-b14)"
echo "Java HotSpot(TM) 64-Bit Server VM (build 25.102-b14, mixed mode)"
EOF
    chmod +x jdk1.8.0_102/bin/java

    cat > jdk1.8.0_102/bin/javac <<'EOF'
#!/bin/bash
echo "javac 1.8.0_102"
EOF
    chmod +x jdk1.8.0_102/bin/javac

    # 创建一个测试的 bashrc 文件
    touch test_bashrc
}

# 清理环境
cleanup_sandbox() {
    cd "$GAME_DIR"
    rm -rf "$SANDBOX"
}

#====================================================
# 第一部分：场景引入
#====================================================
scene_intro() {
    show_level_header 8 "环境配置师"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 新服务器部署 】                         ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 公司新采购了一批服务器，需要部署 Java 应用。"
    echo -e "       你的师傅${GREEN}老王${NC}负责环境配置工作，他叫上你一起学习..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，今天教你配置 Java 环境，这可是基本功！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的师傅！是不是装完 JDK 就能用了？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，年轻人啊，装完可不能直接用！"
    echo -e "        还要配置${YELLOW}环境变量${NC}，系统才知道 JDK 在哪里。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}环境变量？那是什么？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}环境变量就是操作系统用来存储配置信息的变量。"
    echo -e "        比如 ${CYAN}PATH${NC} 变量，系统会在这些路径里找可执行程序。"
    echo -e "        如果不把 JDK 的 bin 目录加到 PATH，"
    echo -e "        你只能切到 JDK 目录才能运行 java 命令！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}原来如此！那要配置哪些环境变量呢？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}JDK 主要配置三个变量："
    echo -e "        • ${CYAN}JAVA_HOME${NC}  - JDK 的安装路径"
    echo -e "        • ${CYAN}CLASSPATH${NC}  - Java 类文件的搜索路径"
    echo -e "        • ${CYAN}PATH${NC}       - 添加 JDK 的可执行命令"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}来，我手把手教你怎么配置！"
    echo ""
    echo -ne "${CYAN}[按任意键开始学习]${NC}"
    read -rsn1
    echo ""
}

#====================================================
# 第二部分：手把手教学
#====================================================
teaching_phase() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 手把手教学 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}我先创建一个练习环境，模拟 JDK 已经安装的情况。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        JDK 路径：${CYAN}$SANDBOX/jdk1.8.0_102${NC}"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：查看目录结构 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：先看看 JDK 目录结构${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}假设我们已经把 JDK 解压到了这个目录。"
    echo -e "        先用 ${CYAN}ls${NC} 看看 JDK 的目录结构。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls 查看当前目录${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        # 检查是否完成目标
        if [[ "$user_cmd" == "ls" ]] || [[ "$user_cmd" == "ls "* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？有个 ${YELLOW}jdk1.8.0_102${NC} 目录。"
            echo -e "        这就是 JDK 的安装目录，也就是我们要设置的 ${CYAN}JAVA_HOME${NC}。"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：查看 bin 目录 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：查看 JDK 的 bin 目录${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}JDK 的 bin 目录存放着 java、javac 等可执行命令。"
    echo -e "        用 ${CYAN}ls jdk1.8.0_102/bin${NC} 看看里面有什么。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls jdk1.8.0_102/bin${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        # 检查是否完成目标
        if [[ "$user_cmd" == *"ls"* ]] && [[ "$user_cmd" == *"jdk"* ]] && [[ "$user_cmd" == *"bin"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}看到了 java 和 javac 命令。"
            echo -e "        这些命令我们需要能在任意位置调用，"
            echo -e "        所以要把这个 bin 目录加到 ${CYAN}PATH${NC} 环境变量。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：理解 JAVA_HOME -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：设置 JAVA_HOME${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}先来设置 ${CYAN}JAVA_HOME${NC}。这个变量指向 JDK 的安装目录。"
    echo ""

    echo -e "${BLUE}【 你 】${NC}为什么要设置这个变量？直接用路径不行吗？"
    echo ""

    echo -e "${GREEN}【老王】${NC}好问题！设置 JAVA_HOME 有几个好处："
    echo -e "        1. 其他变量可以引用它，比如 ${CYAN}\$JAVA_HOME/bin${NC}"
    echo -e "        2. 很多 Java 工具（Maven、Tomcat）会读取这个变量"
    echo -e "        3. 方便以后更换 JDK 版本"
    echo ""
    echo -e "        用 ${CYAN}export${NC} 命令设置并导出环境变量："
    echo ""
    echo -e "        ${CYAN}export JAVA_HOME=$SANDBOX/jdk1.8.0_102${NC}"
    echo ""
    echo -e "        ${WHITE}export${NC} 的作用是让这个变量在子进程中也能访问。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：实际设置 JAVA_HOME -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：动手设置 JAVA_HOME${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在你来设置 JAVA_HOME："
    echo ""
    echo -e "        ${CYAN}export JAVA_HOME=$SANDBOX/jdk1.8.0_102${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：export JAVA_HOME=$SANDBOX/jdk1.8.0_102${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        eval "$user_cmd" 2>&1
        echo ""

        if [[ "$user_cmd" == *"export"* ]] && [[ "$user_cmd" == *"JAVA_HOME"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}设置成功！${NC}现在用 ${CYAN}echo \$JAVA_HOME${NC} 验证一下。"
            echo ""
            break
        fi
    done

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：echo \$JAVA_HOME${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"echo"* ]] && [[ "$user_cmd" == *"JAVA_HOME"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}变量已经设置好了。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：设置 PATH -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：配置 PATH 环境变量${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在要把 JDK 的 bin 目录加到 PATH。"
    echo -e "        ${YELLOW}关键点：${NC}要保留原有的 PATH，在后面追加新路径。"
    echo ""
    echo -e "        ${CYAN}export PATH=\$PATH:\$JAVA_HOME/bin${NC}"
    echo ""
    echo -e "        解释一下这个命令："
    echo -e "        • ${WHITE}\$PATH:${NC}           保留原有的 PATH"
    echo -e "        • ${WHITE}\$JAVA_HOME/bin${NC}   添加 JDK 的 bin 目录"
    echo -e "        • ${WHITE}:${NC}                 用冒号分隔多个路径"
    echo ""
    echo -e "        ${YELLOW}⚠️ 注意：${NC}如果不加 ${WHITE}\$PATH:${NC}，会覆盖原有路径，"
    echo -e "        导致系统命令全部失效！"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：实际设置 PATH -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：动手配置 PATH${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}来，输入命令设置 PATH："
    echo ""
    echo -e "        ${CYAN}export PATH=\$PATH:\$JAVA_HOME/bin${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：export PATH=\$PATH:\$JAVA_HOME/bin${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        eval "$user_cmd" 2>&1
        echo ""

        if [[ "$user_cmd" == *"export"* ]] && [[ "$user_cmd" == *"PATH"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}现在试试运行 java 命令验证配置："
            echo -e "        输入 ${CYAN}java -version${NC}"
            echo ""
            break
        fi
    done

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：java -version${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"java"* ]] && [[ "$user_cmd" == *"version"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}太棒了！${NC}配置成功！java 命令可以正常运行了。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第七步：CLASSPATH -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第七步：配置 CLASSPATH（可选）${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}最后还有个 ${CYAN}CLASSPATH${NC}，用来指定 Java 类库的位置。"
    echo ""

    echo -e "${BLUE}【 你 】${NC}这个一定要设置吗？"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在的 JDK 版本可以不设置，会自动找到标准类库。"
    echo -e "        但很多老项目和企业规范还是会配置它："
    echo ""
    echo -e "        ${CYAN}export CLASSPATH=\$JAVA_HOME/lib${NC}"
    echo ""
    echo -e "        或者配置得更详细一些："
    echo -e "        ${CYAN}export CLASSPATH=.:\$JAVA_HOME/lib${NC}"
    echo -e "        （前面的 ${WHITE}.${NC} 表示当前目录）"
    echo ""

    echo -ne "${CYAN}按回车键进入知识总结...${NC}"
    read -r
}

#====================================================
# 第三部分：知识总结
#====================================================
knowledge_summary() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 知识总结 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}来，我给你总结一下 JDK 环境变量配置的要点："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}JDK 三个核心环境变量${NC}                                     ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【环境变量说明】${NC}"
    echo ""
    echo -e "  ${CYAN}JAVA_HOME${NC}    JDK 的安装目录路径"
    echo -e "               其他变量和工具会引用这个变量"
    echo ""
    echo -e "  ${CYAN}CLASSPATH${NC}    Java 类文件的搜索路径"
    echo -e "               新版本 JDK 可以不设置"
    echo ""
    echo -e "  ${CYAN}PATH${NC}         可执行程序的搜索路径"
    echo -e "               添加 JDK bin 目录，可在任意位置运行 java"
    echo ""

    echo -e "${YELLOW}【标准配置模板】${NC}"
    echo ""
    echo -e "  ${CYAN}export JAVA_HOME=/usr/local/jdk/jdk1.8.0_102${NC}"
    echo -e "  ${CYAN}export CLASSPATH=\$JAVA_HOME/lib${NC}"
    echo -e "  ${CYAN}export PATH=\$PATH:\$JAVA_HOME/bin${NC}"
    echo ""

    echo -e "${YELLOW}【配置步骤】${NC}"
    echo ""
    echo -e "  1. 编辑配置文件：${CYAN}vim ~/.bashrc${NC}"
    echo -e "  2. 在文件末尾添加上面三行配置"
    echo -e "  3. 保存退出，执行：${CYAN}source ~/.bashrc${NC}"
    echo -e "  4. 验证配置：${CYAN}java -version${NC}"
    echo ""

    echo -e "${YELLOW}【配置文件选择】${NC}"
    echo ""
    echo -e "  • ${CYAN}~/.bashrc${NC}        当前用户，每次打开终端生效（推荐）"
    echo -e "  • ${CYAN}~/.bash_profile${NC}  当前用户，登录时生效"
    echo -e "  • ${CYAN}/etc/profile${NC}     系统级，所有用户生效"
    echo ""

    echo -e "${YELLOW}【验证命令】${NC}"
    echo ""
    echo -e "  ${CYAN}echo \$JAVA_HOME${NC}    查看 JAVA_HOME 是否设置"
    echo -e "  ${CYAN}echo \$PATH${NC}         查看 PATH 是否包含 JDK"
    echo -e "  ${CYAN}java -version${NC}      测试 java 命令是否可用"
    echo -e "  ${CYAN}which java${NC}         查看使用的是哪个 java"
    echo ""

    echo -e "${YELLOW}【常见问题】${NC}"
    echo ""
    echo -e "  ${RED}⚠️${NC}  配置后命令不生效？"
    echo -e "      → 需要执行 ${CYAN}source ~/.bashrc${NC} 或重新登录"
    echo ""
    echo -e "  ${RED}⚠️${NC}  配置 PATH 时忘记 ${WHITE}\$PATH:${NC}？"
    echo -e "      → 会覆盖原有路径，导致系统命令无法使用！"
    echo ""
    echo -e "  ${RED}⚠️${NC}  JAVA_HOME 设置错误？"
    echo -e "      → java -version 会报错或找不到命令"
    echo ""

    echo -ne "${CYAN}按回车键进入综合练习...${NC}"
    read -r
}

#====================================================
# 第四部分：综合练习（8道题）
#====================================================
practice_quiz() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 综合练习 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}来做几道题，检验一下学习成果。"
    echo -e "        一共 8 道题，答对 6 道以上就算过关！"
    echo ""

    echo -ne "${CYAN}按回车键开始答题...${NC}"
    read -r

    local score=0
    local total=8

    # 题目1
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 1 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "JAVA_HOME 环境变量应该指向什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} Java 程序的工作目录"
    echo -e "  ${GREEN}[B]${NC} JDK 的安装目录"
    echo -e "  ${GREEN}[C]${NC} Java 类文件目录"
    echo -e "  ${GREEN}[D]${NC} Java 日志目录"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   JAVA_HOME 指向 JDK 的安装根目录"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}export${NC} 命令的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 删除环境变量"
    echo -e "  ${GREEN}[B]${NC} 临时设置变量"
    echo -e "  ${GREEN}[C]${NC} 导出变量，使子进程可以访问"
    echo -e "  ${GREEN}[D]${NC} 导入变量"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   export 导出变量，使其在子进程中也可用"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}export PATH=\$PATH:\$JAVA_HOME/bin${NC} 中的 ${CYAN}\$PATH:${NC} 的作用是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 保留原有 PATH，在后面追加新路径"
    echo -e "  ${GREEN}[B]${NC} 替换原有 PATH"
    echo -e "  ${GREEN}[C]${NC} 删除原有 PATH"
    echo -e "  ${GREEN}[D]${NC} 备份原有 PATH"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   \$PATH: 保留原有路径，避免覆盖系统命令"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "修改 ${CYAN}~/.bashrc${NC} 后，如何使配置立即生效？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} reboot"
    echo -e "  ${GREEN}[B]${NC} source ~/.bashrc"
    echo -e "  ${GREEN}[C]${NC} restart bash"
    echo -e "  ${GREEN}[D]${NC} refresh ~/.bashrc"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   source ~/.bashrc 可以重新加载配置文件"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "以下哪个配置文件对所有用户生效？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} ~/.bashrc"
    echo -e "  ${GREEN}[B]${NC} ~/.bash_profile"
    echo -e "  ${GREEN}[C]${NC} /etc/profile"
    echo -e "  ${GREEN}[D]${NC} ~/.profile"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   /etc/profile 是系统级配置，对所有用户生效"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看 JAVA_HOME 的值，应该使用什么命令？"
    echo ""
    echo -e "提示：______ \$JAVA_HOME"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "echo" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 echo \$JAVA_HOME${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 echo${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "配置 CLASSPATH，应该指向 JDK 的哪个目录？"
    echo ""
    echo -e "export CLASSPATH=\$JAVA_HOME/______"
    echo ""
    echo -ne "请填写空格处的目录名: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "lib" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 lib${NC}"
        echo -e "   CLASSPATH 指向 \$JAVA_HOME/lib"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出配置 JAVA_HOME 的完整命令"
    echo -e "（假设 JDK 安装在 /usr/local/jdk/jdk1.8.0_102）"
    echo ""
    echo -e "格式：export JAVA_HOME=路径"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"export"* ]] && [[ "$clean_ans" == *"JAVA_HOME"* ]] && [[ "$clean_ans" == *"/usr/local/jdk/jdk1.8.0_102"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：export JAVA_HOME=/usr/local/jdk/jdk1.8.0_102"
    fi
    echo ""
    echo -ne "${CYAN}按回车查看成绩...${NC}"
    read -r

    # 显示成绩
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 练习成绩 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "        答对题数：${YELLOW}$score${NC} / $total"
    echo ""

    if [[ $score -ge 6 ]]; then
        echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}║     恭喜过关！你已经掌握了 JDK 环境变量配置技巧！        ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错！以后配置其他环境（Maven、Gradle）也是类似的。"
        echo -e "        这些都是基本功，多练习就熟练了！"
        echo ""
        cleanup_sandbox
        echo -ne "${CYAN}按回车键返回...${NC}"
        read -r
        return 0
    else
        echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}║     还需要再练习一下，建议重新学习本关卡                 ║${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}环境变量配置确实需要多练习。要不要再来一遍？"
        echo ""
        echo -e "  ${GREEN}[1]${NC} 重新学习本关"
        echo -e "  ${GREEN}[2]${NC} 返回主菜单"
        echo ""
        echo -ne "请选择: "
        read -r choice

        cleanup_sandbox

        if [[ "$choice" == "1" ]]; then
            exec "$0"
        fi
        return 1
    fi
}

#====================================================
# 主流程
#====================================================
main() {
    scene_intro
    teaching_phase
    knowledge_summary
    practice_quiz
}

main
