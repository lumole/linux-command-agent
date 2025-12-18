#!/bin/bash

#====================================================
# 第2关：文件统计专家 - 学习 wc 统计文件数量
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level2_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX/logs"
    mkdir -p "$SANDBOX/config"
    mkdir -p "$SANDBOX/backup"
    cd "$SANDBOX"

    # 创建测试文件
    for i in {1..12}; do
        echo "Log entry $i - $(date)" > "logs/app_$i.log"
    done
    for i in {1..5}; do
        echo "config_$i=value" > "config/setting_$i.conf"
    done
    for i in {1..3}; do
        echo "backup data $i" > "backup/data_$i.bak"
    done

    # 创建一个多行文件用于演示
    cat > logs/error.log << 'EOF'
2024-01-15 10:00:01 ERROR Database connection failed
2024-01-15 10:00:02 ERROR Retry attempt 1
2024-01-15 10:00:03 ERROR Retry attempt 2
2024-01-15 10:00:04 INFO  Connection restored
2024-01-15 10:00:05 ERROR API timeout
2024-01-15 10:00:06 WARN  High memory usage
2024-01-15 10:00:07 ERROR Disk space low
2024-01-15 10:00:08 INFO  Cleanup started
EOF
}

cleanup_sandbox() {
    cd "$GAME_DIR"
    rm -rf "$SANDBOX"
}

#====================================================
# 第一部分：场景引入
#====================================================
scene_intro() {
    show_level_header 2 "文件统计专家"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 实习第二天 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 实习第二天，你来到公司，发现老王正在和项目经理通话..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    echo ""
    echo -e "${GREEN}【老王】${NC}（对着电话）好的好的，我马上统计一下..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}（挂断电话）哎，小伙子来了啊。刚才经理问我几个问题："
    echo ""
    echo -e "        ${WHITE}1. 日志目录下有多少个文件？${NC}"
    echo -e "        ${WHITE}2. 错误日志里有多少行？${NC}"
    echo -e "        ${WHITE}3. 错误日志里有多少个 ERROR？${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}这...需要一个一个数吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，当然不用！今天教你一个非常实用的命令 - ${YELLOW}wc${NC}"
    echo -e "        用它可以秒速统计这些数据！"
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

    echo -e "${GREEN}【老王】${NC}老规矩，先创建一个练习环境。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        里面有 logs、config、backup 三个子目录。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 认识 wc 命令 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  认识 wc 命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}wc 是 ${CYAN}word count${NC} 的缩写，用来统计文本。"
    echo ""
    echo -e "        它可以统计三种东西："
    echo ""
    echo -e "        ${CYAN}wc -l${NC}  统计${YELLOW}行数${NC}（lines）   ← 最常用！"
    echo -e "        ${CYAN}wc -w${NC}  统计${YELLOW}单词数${NC}（words）"
    echo -e "        ${CYAN}wc -c${NC}  统计${YELLOW}字节数${NC}（characters/bytes）"
    echo ""
    echo -e "        今天我们主要学 ${CYAN}-l${NC}，因为统计行数用得最多。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：查看目录结构 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：看看目录里有什么${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}先用 ${CYAN}ls logs${NC} 看看日志目录里有什么文件。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls logs 查看日志目录${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "ls logs" || "$user_cmd" == "ls logs/" ]]; then
            echo -e "${GREEN}【老王】${NC}看到有 13 个文件。但如果文件很多，数起来就麻烦了。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：ls 配合 wc -l -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：用 wc -l 自动统计文件数${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在用管道把 ls 的结果传给 wc -l："
    echo ""
    echo -e "        ${CYAN}ls logs | wc -l${NC}"
    echo ""
    echo -e "        原理：ls 输出的每个文件名占一行，wc -l 统计行数。"
    echo -e "        所以，行数 = 文件数！"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls logs | wc -l${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "ls logs | wc -l" || "$user_cmd" == "ls logs/ | wc -l" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}看！${NC}一下子就知道有 13 个文件了！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：ll | wc -l 的坑 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：注意 ll | wc -l 的小坑${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}有些人习惯用 ${CYAN}ll${NC}（就是 ls -l）来看文件。"
    echo -e "        但是用 ll | wc -l 统计会有个小问题。"
    echo ""
    echo -e "        试试 ${CYAN}ls -l logs | wc -l${NC}："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls -l logs | wc -l${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"ls -l"* && "$user_cmd" == *"wc -l"* ]]; then
            echo -e "${GREEN}【老王】${NC}看，结果是 ${YELLOW}14${NC}，比实际文件数多了 1！"
            echo ""
            echo -e "        ${WHITE}为什么呢？${NC}"
            echo -e "        因为 ls -l 的第一行输出是 \"total xxx\"（总大小）"
            echo -e "        它也被算成一行了！"
            echo ""
            echo -e "        所以用 ${CYAN}ls -l | wc -l${NC} 时，${RED}结果要减 1${NC} 才是真正的文件数。"
            echo -e "        或者干脆用 ${CYAN}ls | wc -l${NC} 更省事！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：统计文件行数 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：统计文件有多少行${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}wc -l 还可以直接统计文件内容有多少行。"
    echo ""
    echo -e "        logs 目录下有个 error.log，我们来看看它有多少行。"
    echo ""
    echo -e "        输入：${CYAN}wc -l logs/error.log${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 wc -l logs/error.log${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "wc -l logs/error.log" ]]; then
            echo -e "${GREEN}【老王】${NC}error.log 有 ${YELLOW}8 行${NC}！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：配合 grep 统计特定内容 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：统计日志中有多少个 ERROR${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}经理还问有多少个 ERROR。这就要组合使用了！"
    echo ""
    echo -e "        思路："
    echo -e "        1. 用 ${CYAN}grep ERROR${NC} 从日志中筛选出包含 ERROR 的行"
    echo -e "        2. 用 ${CYAN}wc -l${NC} 统计有多少行"
    echo ""
    echo -e "        输入：${CYAN}grep ERROR logs/error.log | wc -l${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 grep ERROR logs/error.log | wc -l${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "grep ERROR logs/error.log | wc -l" ]]; then
            echo -e "${GREEN}【老王】${NC}共有 ${YELLOW}5 个 ERROR${NC}！"
            echo ""
            echo -e "        这就是 ${CYAN}grep + wc -l${NC} 的经典组合！"
            echo -e "        以后统计日志里的错误数、警告数都可以这样用。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：一次统计多个文件 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：一次统计多个文件的行数${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}还有个小技巧：wc -l 可以同时统计多个文件！"
    echo ""
    echo -e "        输入：${CYAN}wc -l logs/*.log${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 wc -l logs/*.log${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "wc -l logs/*.log" ]]; then
            echo -e "${GREEN}【老王】${NC}看，每个文件的行数都列出来了，最后还有个 ${YELLOW}total${NC} 总计！"
            echo ""
            break
        fi
    done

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

    echo -e "${GREEN}【老王】${NC}今天学的内容很实用，来总结一下："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}wc -l${NC}  统计行数（最常用）                                 ${WHITE}│${NC}"
    echo -e "${WHITE}│  ${YELLOW}wc -w${NC}  统计单词数                                         ${WHITE}│${NC}"
    echo -e "${WHITE}│  ${YELLOW}wc -c${NC}  统计字节数                                         ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【常用组合】${NC}"
    echo ""
    echo -e "  ${CYAN}ls | wc -l${NC}              统计目录下的文件数"
    echo -e "  ${CYAN}wc -l 文件名${NC}            统计文件有多少行"
    echo -e "  ${CYAN}grep xxx | wc -l${NC}        统计包含 xxx 的行数"
    echo -e "  ${CYAN}wc -l *.txt${NC}             统计多个文件的行数"
    echo ""

    echo -e "${YELLOW}【注意事项】${NC}"
    echo ""
    echo -e "  ${RED}⚠️${NC}  ls -l | wc -l 结果要减 1（因为有 total 行）"
    echo -e "  ${GREEN}✓${NC}   建议用 ls | wc -l 更准确"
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

    echo -e "${GREEN}【老王】${NC}好，现在测试一下你掌握得怎么样。"
    echo -e "        一共 8 道题，答对 6 道以上过关！"
    echo ""

    echo -ne "${CYAN}按回车键开始答题...${NC}"
    read -r

    local score=0
    local total=8

    # 题目1
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 1 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "wc 是什么的缩写？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} web counter"
    echo -e "  ${GREEN}[B]${NC} word count"
    echo -e "  ${GREEN}[C]${NC} work command"
    echo -e "  ${GREEN}[D]${NC} write character"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！wc = word count${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B - word count${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "wc -l 的作用是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 统计字节数"
    echo -e "  ${GREEN}[B]${NC} 统计单词数"
    echo -e "  ${GREEN}[C]${NC} 统计行数"
    echo -e "  ${GREEN}[D]${NC} 统计文件数"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！-l 统计行数（lines）${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C - 统计行数${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要统计当前目录下有多少个文件，正确的命令是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} wc -l"
    echo -e "  ${GREEN}[B]${NC} ls -l"
    echo -e "  ${GREEN}[C]${NC} ls | wc -l"
    echo -e "  ${GREEN}[D]${NC} ls wc -l"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！ls | wc -l 可以统计文件数${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C - ls | wc -l${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "ls -l | wc -l 的结果比实际文件数多 1，是因为？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 包含了隐藏文件"
    echo -e "  ${GREEN}[B]${NC} ls -l 输出的第一行是 \"total xxx\""
    echo -e "  ${GREEN}[C]${NC} 计算了目录本身"
    echo -e "  ${GREEN}[D]${NC} wc 命令的 bug"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！ls -l 第一行输出 total 也被计数了${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要统计 app.log 文件中有多少行包含 \"ERROR\"，正确的命令是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} grep ERROR app.log"
    echo -e "  ${GREEN}[B]${NC} wc -l ERROR app.log"
    echo -e "  ${GREEN}[C]${NC} grep ERROR app.log | wc -l"
    echo -e "  ${GREEN}[D]${NC} wc ERROR app.log -l"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！先 grep 筛选，再 wc -l 统计${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "wc 命令中，统计行数的参数是？"
    echo ""
    echo -e "wc ____  文件名"
    echo ""
    echo -ne "请填写参数（如 -x 格式）: "
    read -r ans
    if [[ "$ans" == "-l" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -l${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "统计 /var/log 目录下有多少个文件的命令是？"
    echo ""
    echo -e "ls /var/log | ____"
    echo ""
    echo -ne "请填写空格处（如 xxx -x 格式）: "
    read -r ans
    if [[ "$ans" == "wc -l" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 wc -l${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：统计 system.log 文件中有多少行包含 \"WARN\""
    echo ""
    echo -ne "请输入命令: "
    read -r ans

    if [[ "$ans" == *"grep"* ]] && [[ "$ans" == *"WARN"* ]] && [[ "$ans" == *"system.log"* ]] && [[ "$ans" == *"wc"* ]] && [[ "$ans" == *"-l"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：grep WARN system.log | wc -l"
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
        echo -e "${GREEN}║     🎉  恭喜过关！你已经掌握了 wc 统计技巧！             ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}小伙子不错！这下汇报数据就快多了。"
        echo -e "        明天教你怎么监控 SSH 连接数。"
        echo ""
        cleanup_sandbox
        echo -ne "${CYAN}按回车键返回...${NC}"
        read -r
        return 0
    else
        echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}║     📖  还需要再练习一下，建议重新学习本关卡             ║${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}没关系，多练几遍就熟了。要再来一遍吗？"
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
