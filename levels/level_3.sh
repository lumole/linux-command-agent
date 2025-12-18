#!/bin/bash

#====================================================
# 第3关：连接监控员 - 学习查看 SSH/FTP 连接数
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

#====================================================
# 第一部分：场景引入
#====================================================
scene_intro() {
    show_level_header 3 "连接监控员"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 实习第三天 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 实习第三天早上，你刚到公司就看到老王神情严肃..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    echo ""
    echo -e "${GREEN}【老王】${NC}糟了！安全部门说我们服务器可能被暴力破解了！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}啊？那怎么办？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}先别慌，我们先查一下现在有多少 SSH 连接。"
    echo -e "        如果连接数异常多，可能真的有问题。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}怎么查连接数呢？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}用 ${YELLOW}netstat${NC} 和 ${YELLOW}ps${NC} 命令！"
    echo -e "        这两个是运维监控的基础命令，今天正好教你。"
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

    echo -e "${GREEN}【老王】${NC}先给你介绍两个核心命令："
    echo ""
    echo -e "        ${CYAN}netstat${NC} - 显示网络连接状态"
    echo -e "        ${CYAN}ps${NC}      - 显示进程状态"
    echo ""
    echo -e "${YELLOW}注意：${NC}这两个命令会显示你当前系统的真实信息。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 认识 netstat -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  认识 netstat 命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}${CYAN}netstat${NC} 是 network statistics 的缩写。"
    echo -e "        它能显示：网络连接、路由表、接口统计等信息。"
    echo ""
    echo -e "        ${WHITE}常用参数：${NC}"
    echo -e "        ${CYAN}-a${NC}  显示所有连接（all）"
    echo -e "        ${CYAN}-n${NC}  以数字形式显示地址和端口（不做DNS解析，更快）"
    echo -e "        ${CYAN}-t${NC}  只显示 TCP 连接"
    echo -e "        ${CYAN}-u${NC}  只显示 UDP 连接"
    echo -e "        ${CYAN}-l${NC}  只显示监听状态（listening）"
    echo -e "        ${CYAN}-p${NC}  显示进程信息"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：查看网络连接 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：查看网络连接${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}先用 netstat 看看当前的网络连接状态。"
    echo ""
    echo -e "        输入：${CYAN}netstat | head -20${NC}"
    echo ""
    echo -e "        （head -20 只显示前 20 行，免得输出太多）"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 netstat | head -20${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"netstat"* && "$user_cmd" == *"head"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？每一行代表一个网络连接。"
            echo -e "        现在我们要找出其中的 SSH 连接。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：过滤 SSH 连接 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：过滤 SSH 连接${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}还记得 grep 吗？我们用它过滤出 SSH 相关的连接。"
    echo ""
    echo -e "        SSH 的默认端口是 ${YELLOW}22${NC}。"
    echo ""
    echo -e "        ${WHITE}注意：${NC}直接 grep 22 会匹配到很多无关内容！"
    echo -e "        我们要用 ${CYAN}[.:]22${NC} 来精确匹配端口号。"
    echo ""
    echo -e "        输入：${CYAN}netstat -an | grep '[.:]22'${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 netstat -an | grep '[.:]22'${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"netstat"* && "$user_cmd" == *"grep"* ]]; then
            echo -e "${GREEN}【老王】${NC}这样就精确筛选出了端口 22 相关的连接！"
            echo -e "        ${WHITE}[.:]22${NC} 表示匹配 .22 或 :22（适配不同系统格式）"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：统计 SSH 连接数 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：统计 SSH 连接数${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在加上 wc -l，统计连接数！"
    echo ""
    echo -e "        输入：${CYAN}netstat -an | grep :22 | wc -l${NC}"
    echo ""
    echo -e "        用 ${CYAN}:22${NC} 更精确，避免匹配到其他包含22的内容。"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 netstat -an | grep :22 | wc -l${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"netstat"* && "$user_cmd" == *"grep"* && "$user_cmd" == *"wc"* ]]; then
            echo -e "${GREEN}【老王】${NC}这就是统计 SSH 连接数的完整命令！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：认识 ps 命令 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：用 ps 查看进程${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}除了 netstat，还可以用 ${CYAN}ps${NC} 命令查看进程。"
    echo ""
    echo -e "        ${CYAN}ps${NC} 是 process status 的缩写。"
    echo ""
    echo -e "        常用参数组合：${CYAN}ps -ef${NC} 或 ${CYAN}ps aux${NC}"
    echo -e "        ${CYAN}-e${NC}  显示所有进程（every）"
    echo -e "        ${CYAN}-f${NC}  完整格式输出（full）"
    echo ""
    echo -e "        输入：${CYAN}ps -ef | head -10${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ps -ef | head -10${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"ps"* && "$user_cmd" == *"head"* ]]; then
            echo -e "${GREEN}【老王】${NC}ps -ef 列出了所有进程！"
            echo -e "        每行显示：用户、进程ID、父进程ID、启动时间、命令等"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：查看 sshd 进程 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：查看 SSH 服务进程${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}SSH 服务的进程叫 ${CYAN}sshd${NC}（SSH daemon）。"
    echo ""
    echo -e "        我们可以用 ps -ef 配合 grep 找出它："
    echo ""
    echo -e "        输入：${CYAN}ps -ef | grep ssh${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ps -ef | grep ssh${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"ps"* && "$user_cmd" == *"grep"* && "$user_cmd" == *"ssh"* ]]; then
            echo -e "${GREEN}【老王】${NC}这样就能看到所有 SSH 相关的进程了！"
            echo -e "        注意：结果里可能包含你执行的 grep ssh 命令本身。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：排除 grep 自身 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：排除 grep 自身${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}刚才说结果里会包含 grep 命令本身，有个技巧可以排除它："
    echo ""
    echo -e "        ${CYAN}ps -ef | grep ssh | grep -v grep${NC}"
    echo ""
    echo -e "        ${CYAN}grep -v${NC} 表示排除匹配的行（-v = invert）"
    echo ""
    echo -e "        或者用更巧妙的方式："
    echo -e "        ${CYAN}ps -ef | grep [s]sh${NC}"
    echo -e "        用 [s]sh 代替 ssh，grep 命令本身就不会匹配了。"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ps -ef | grep ssh | grep -v grep${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"ps"* && "$user_cmd" == *"grep"* ]]; then
            echo -e "${GREEN}【老王】${NC}现在结果就干净多了！"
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

    echo -e "${GREEN}【老王】${NC}今天学了两个重要的监控命令，总结一下："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}netstat${NC}  查看网络连接状态                                ${WHITE}│${NC}"
    echo -e "${WHITE}│  ${YELLOW}ps -ef${NC}   查看所有进程状态                                ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【常用命令】${NC}"
    echo ""
    echo -e "  ${CYAN}netstat -an | grep :22 | wc -l${NC}    统计 SSH 连接数"
    echo -e "  ${CYAN}ps -ef | grep sshd${NC}                查看 SSH 进程"
    echo -e "  ${CYAN}ps -ef | grep xxx | grep -v grep${NC}  排除 grep 自身"
    echo -e "  ${CYAN}netstat -tunlp${NC}                    查看监听端口"
    echo -e "  ${CYAN}netstat -an | grep ESTABLISHED${NC}    查看已建立的连接"
    echo ""

    echo -e "${YELLOW}【参数速记】${NC}"
    echo ""
    echo -e "  ${CYAN}netstat${NC}: -a(all) -n(数字) -t(tcp) -u(udp) -l(listen) -p(进程)"
    echo -e "  ${CYAN}ps${NC}:      -e(所有进程) -f(完整格式)"
    echo -e "  ${CYAN}grep${NC}:    -v(排除) -i(忽略大小写) -c(只显示计数)"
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

    echo -e "${GREEN}【老王】${NC}好，现在来测试一下。8 道题，答对 6 道过关！"
    echo ""

    echo -ne "${CYAN}按回车键开始答题...${NC}"
    read -r

    local score=0
    local total=8

    # 题目1
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 1 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "netstat 是什么的缩写？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} network state"
    echo -e "  ${GREEN}[B]${NC} network statistics"
    echo -e "  ${GREEN}[C]${NC} network status"
    echo -e "  ${GREEN}[D]${NC} net statement"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！netstat = network statistics${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "ps -ef 中的 -e 参数表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示环境变量"
    echo -e "  ${GREEN}[B]${NC} 显示错误信息"
    echo -e "  ${GREEN}[C]${NC} 显示所有进程"
    echo -e "  ${GREEN}[D]${NC} 显示扩展信息"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！-e 表示 every，显示所有进程${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "SSH 服务的进程名是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} ssh"
    echo -e "  ${GREEN}[B]${NC} sshd"
    echo -e "  ${GREEN}[C]${NC} ssh-server"
    echo -e "  ${GREEN}[D]${NC} openssh"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！sshd = SSH daemon${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B - sshd${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "grep -v 的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示版本信息"
    echo -e "  ${GREEN}[B]${NC} 详细模式输出"
    echo -e "  ${GREEN}[C]${NC} 排除匹配的行"
    echo -e "  ${GREEN}[D]${NC} 只显示文件名"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！-v = invert，排除匹配的行${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "SSH 的默认端口号是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 21"
    echo -e "  ${GREEN}[B]${NC} 22"
    echo -e "  ${GREEN}[C]${NC} 23"
    echo -e "  ${GREEN}[D]${NC} 80"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！SSH 默认端口是 22${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B - 22${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "查看所有进程的命令是？"
    echo ""
    echo -e "ps ______"
    echo ""
    echo -ne "请填写参数: "
    read -r ans
    if [[ "$ans" == "-ef" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -ef${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要排除 grep 命令本身，应该用什么参数？"
    echo ""
    echo -e "grep xxx | grep ____ grep"
    echo ""
    echo -ne "请填写参数（如 -x 格式）: "
    read -r ans
    if [[ "$ans" == "-v" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -v${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：统计当前有多少个 SSH 连接（使用端口 22）"
    echo ""
    echo -ne "请输入命令: "
    read -r ans

    if [[ "$ans" == *"netstat"* ]] && [[ "$ans" == *"grep"* ]] && [[ "$ans" == *"22"* ]] && [[ "$ans" == *"wc"* ]] && [[ "$ans" == *"-l"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：netstat -an | grep :22 | wc -l"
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
        echo -e "${GREEN}║     🎉  恭喜过关！你已经掌握了连接监控技巧！             ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错！以后查连接数就靠你了。"
        echo -e "        明天教你怎么查配置文件。"
        echo ""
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
        echo -e "${GREEN}【老王】${NC}netstat 和 ps 确实需要多练。再来一遍？"
        echo ""
        echo -e "  ${GREEN}[1]${NC} 重新学习本关"
        echo -e "  ${GREEN}[2]${NC} 返回主菜单"
        echo ""
        echo -ne "请选择: "
        read -r choice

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
