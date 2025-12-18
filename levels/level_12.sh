#!/bin/bash

#====================================================
# 第12关：传输特工 - 学习 sftp 文件传输
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level12_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建模拟的本地文件
    echo "App Config Version 1.0" > app_config.conf
    echo "Database settings..." >> app_config.conf

    echo "System Log Entry 1" > system.log
    echo "System Log Entry 2" >> system.log

    mkdir -p backup
    echo "backup data 2024" > backup/data_20241201.tar.gz

    # 创建模拟的远程服务器目录
    mkdir -p "$SANDBOX/remote_server"
    mkdir -p "$SANDBOX/remote_server/configs"
    mkdir -p "$SANDBOX/remote_server/logs"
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
    show_level_header 12 "传输特工"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 紧急任务 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 今天公司新上线了一台应用服务器，需要把本地的配置文件"
    echo -e "       传输到远程服务器上。师傅${GREEN}老王${NC}正在准备操作..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，现在有个任务：把这个配置文件传到新服务器上。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的师傅！用 SSH 登录上去，然后复制粘贴？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，那样太麻烦了！如果是几十个文件呢？还是几个 GB 的文件？"
    echo -e "        SSH 能登录服务器，但传文件要用专门的工具。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}那用什么呢？FTP 吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}${YELLOW}FTP 不安全${NC}，密码和数据都是明文传输！"
    echo -e "        现在都用 ${CYAN}SFTP${NC}（SSH File Transfer Protocol）。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}SFTP？跟 SSH 有什么关系吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}SFTP 就是基于 SSH 的安全文件传输协议！"
    echo -e "        ${CYAN}所有数据都加密${NC}，跟 SSH 一样安全。"
    echo -e "        而且能像 FTP 一样，上传、下载、浏览目录。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}这是运维必备技能之一。来，我手把手教你！"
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

    echo -e "${GREEN}【老王】${NC}我先给你创建一个模拟环境，这样不会影响真实服务器。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        我已经准备好了一些测试文件。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：查看本地文件 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：先看看本地有什么文件需要传输${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}传文件前要先确认有什么文件。输入 ${CYAN}ls -lh${NC} 看看。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls -lh 查看文件详情（带大小）${NC}"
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
        if [[ "$user_cmd" == "ls"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？有：${NC}"
            echo -e "        • ${YELLOW}app_config.conf${NC} - 应用配置文件"
            echo -e "        • ${YELLOW}system.log${NC} - 系统日志"
            echo -e "        • ${YELLOW}backup/${NC} - 备份目录"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：理解 SFTP 概念 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：认识 SFTP 命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}SFTP 的使用很简单。连接服务器的命令是："
    echo ""
    echo -e "        ${CYAN}sftp 用户名@服务器地址${NC}"
    echo ""
    echo -e "        比如："
    echo -e "        ${CYAN}sftp root@192.168.1.100${NC}"
    echo -e "        ${CYAN}sftp admin@app-server.com${NC}"
    echo ""
    echo -e "        连接后会进入 SFTP 的交互界面，就像登录到一个特殊的终端。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：SFTP 常用命令 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：SFTP 常用命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}进入 SFTP 后，有两套命令要记住："
    echo ""
    echo -e "${WHITE}【远程服务器操作】${NC}"
    echo -e "  ${CYAN}ls${NC}      - 列出远程目录文件"
    echo -e "  ${CYAN}cd${NC}      - 切换远程目录"
    echo -e "  ${CYAN}pwd${NC}     - 显示远程当前目录"
    echo -e "  ${CYAN}mkdir${NC}   - 创建远程目录"
    echo ""
    echo -e "${WHITE}【本地电脑操作】（命令前加 l）${NC}"
    echo -e "  ${CYAN}lls${NC}     - 列出本地目录文件"
    echo -e "  ${CYAN}lcd${NC}     - 切换本地目录"
    echo -e "  ${CYAN}lpwd${NC}    - 显示本地当前目录"
    echo ""
    echo -e "${WHITE}【文件传输】${NC}"
    echo -e "  ${CYAN}put${NC}     - 上传文件（本地 → 远程）"
    echo -e "  ${CYAN}get${NC}     - 下载文件（远程 → 本地）"
    echo -e "  ${CYAN}exit${NC}    - 退出 SFTP"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：模拟上传操作 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：模拟上传文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}在真实的 SFTP 会话中，上传文件用 ${CYAN}put${NC} 命令："
    echo ""
    echo -e "        ${WHITE}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "        ${WHITE}│  ${CYAN}put 本地文件 远程路径${NC}                                ${WHITE}│${NC}"
    echo -e "        ${WHITE}│                                                     │${NC}"
    echo -e "        ${WHITE}│  例如：put app_config.conf /etc/app/                ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  把本地文件上传到远程的 /etc/app/ 目录              ${WHITE}│${NC}"
    echo -e "        ${WHITE}└─────────────────────────────────────────────────────┘${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}因为我们没有真实的远程服务器，所以用 ${CYAN}cp${NC} 命令来模拟。"
    echo -e "        我创建了一个 ${YELLOW}remote_server/${NC} 目录来模拟远程服务器。"
    echo ""
    echo -e "        ${WHITE}现在请输入：${NC}${CYAN}cp app_config.conf remote_server/configs/${NC}"
    echo ""
    echo -e "        这模拟了 SFTP 的 put 上传操作。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 cp app_config.conf remote_server/configs/${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        # 检查是否完成
        if [[ -f "remote_server/configs/app_config.conf" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}文件「上传」成功。"
            echo ""
            echo -e "        ${WHITE}对比一下：${NC}"
            echo -e "        • 模拟命令：${CYAN}cp app_config.conf remote_server/configs/${NC}"
            echo -e "        • SFTP命令：${CYAN}put app_config.conf /etc/app/${NC}"
            echo ""
            echo -e "        原理是一样的：把本地文件复制到远程位置。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：验证上传结果 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：验证上传结果${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}上传后要验证一下，看看远程服务器上是否有这个文件。"
    echo -e "        在 SFTP 中用 ${CYAN}ls${NC} 查看远程目录。"
    echo -e "        我们现在用 ls 看看 remote_server/configs/ 目录。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls remote_server/configs/${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"ls"* ]] && [[ "$user_cmd" == *"remote_server/configs"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}文件已经在远程服务器上了。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：批量操作 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：批量传输文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}SFTP 还支持批量操作："
    echo ""
    echo -e "        ${CYAN}mput *.txt${NC}  - 上传所有 txt 文件（m = multiple）"
    echo -e "        ${CYAN}mget *.log${NC}  - 下载所有 log 文件"
    echo ""
    echo -e "        在我们的例子中，如果要把多个文件传到 remote_server/logs/"
    echo -e "        可以用通配符。试试把所有 .log 文件复制过去。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 cp *.log remote_server/logs/${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行中...${NC}"
        eval "$user_cmd" 2>&1
        echo ""

        # 检查是否完成
        if ls remote_server/logs/*.log &>/dev/null; then
            echo -e "${GREEN}【老王】${NC}${GREEN}太棒了！${NC}批量传输就是这么简单。"
            echo -e "        在 SFTP 中，命令是 ${CYAN}mput *.log${NC}"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下今天学到的 SFTP 知识："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}sftp 用户名@服务器                                ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【连接服务器】${NC}"
    echo ""
    echo -e "  ${CYAN}sftp user@192.168.1.1${NC}       连接到远程服务器"
    echo -e "  ${CYAN}sftp user@example.com${NC}       用域名连接"
    echo ""

    echo -e "${YELLOW}【远程操作命令】${NC}"
    echo ""
    echo -e "  ${CYAN}ls${NC}           列出远程目录文件"
    echo -e "  ${CYAN}cd${NC}           切换远程目录"
    echo -e "  ${CYAN}pwd${NC}          显示远程当前目录"
    echo -e "  ${CYAN}mkdir${NC}        创建远程目录"
    echo ""

    echo -e "${YELLOW}【本地操作命令】（前面加 l）${NC}"
    echo ""
    echo -e "  ${CYAN}lls${NC}          列出本地目录文件"
    echo -e "  ${CYAN}lcd${NC}          切换本地目录"
    echo -e "  ${CYAN}lpwd${NC}         显示本地当前目录"
    echo ""

    echo -e "${YELLOW}【文件传输】${NC}"
    echo ""
    echo -e "  ${CYAN}put file path${NC}     上传文件"
    echo -e "  ${CYAN}get file path${NC}     下载文件"
    echo -e "  ${CYAN}mput *.txt${NC}        批量上传"
    echo -e "  ${CYAN}mget *.log${NC}        批量下载"
    echo ""

    echo -e "${YELLOW}【完整操作流程】${NC}"
    echo ""
    echo -e "  ${WHITE}1.${NC} 连接服务器：   ${CYAN}sftp user@host${NC}"
    echo -e "  ${WHITE}2.${NC} 查看远程目录： ${CYAN}ls${NC}"
    echo -e "  ${WHITE}3.${NC} 上传文件：     ${CYAN}put test.txt /path/${NC}"
    echo -e "  ${WHITE}4.${NC} 验证上传：     ${CYAN}ls /path/${NC}"
    echo -e "  ${WHITE}5.${NC} 退出：         ${CYAN}exit${NC}"
    echo ""

    echo -e "${YELLOW}【与其他工具对比】${NC}"
    echo ""
    echo -e "  ${CYAN}SFTP${NC}   - 交互式传输，适合手动操作"
    echo -e "  ${CYAN}SCP${NC}    - 单命令传输，适合脚本自动化"
    echo -e "  ${CYAN}rsync${NC}  - 增量同步，适合大文件/目录"
    echo ""

    echo -e "${YELLOW}【安全优势】${NC}"
    echo ""
    echo -e "  ${GREEN}✓${NC} 基于 SSH，全程加密"
    echo -e "  ${GREEN}✓${NC} 使用 SSH 密钥认证"
    echo -e "  ${GREEN}✓${NC} 比 FTP 安全得多（FTP 明文传输）"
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

    echo -e "${GREEN}【老王】${NC}好，现在考考你，看看掌握得怎么样。"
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
    echo -e "SFTP 是基于什么协议的？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} FTP 协议"
    echo -e "  ${GREEN}[B]${NC} HTTP 协议"
    echo -e "  ${GREEN}[C]${NC} SSH 协议"
    echo -e "  ${GREEN}[D]${NC} TCP 协议"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   SFTP 基于 SSH 协议，全程加密，非常安全"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "在 SFTP 中，上传文件使用什么命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} send"
    echo -e "  ${GREEN}[B]${NC} upload"
    echo -e "  ${GREEN}[C]${NC} put"
    echo -e "  ${GREEN}[D]${NC} push"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   put 命令用于上传文件到远程服务器"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "在 SFTP 中，${CYAN}lls${NC} 命令的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 列出远程目录文件"
    echo -e "  ${GREEN}[B]${NC} 列出本地目录文件"
    echo -e "  ${GREEN}[C]${NC} 显示长列表"
    echo -e "  ${GREEN}[D]${NC} 登录服务器"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   l 开头的命令都是操作本地的（l = local）"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何连接到服务器 192.168.1.100 的 admin 用户？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} sftp admin@192.168.1.100"
    echo -e "  ${GREEN}[B]${NC} sftp 192.168.1.100 admin"
    echo -e "  ${GREEN}[C]${NC} sftp -u admin 192.168.1.100"
    echo -e "  ${GREEN}[D]${NC} sftp connect admin@192.168.1.100"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   格式是：sftp 用户名@服务器地址"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "从远程服务器下载文件使用什么命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} download"
    echo -e "  ${GREEN}[B]${NC} fetch"
    echo -e "  ${GREEN}[C]${NC} get"
    echo -e "  ${GREEN}[D]${NC} pull"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   get 命令用于从远程服务器下载文件"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "在 SFTP 中，要批量上传所有 txt 文件，应该用什么命令？"
    echo ""
    echo -e "提示：______ *.txt"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "mput" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 mput *.txt${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 mput${NC}"
        echo -e "   m 表示 multiple（多个），mput = 批量上传"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "在 SFTP 中，查看远程服务器当前目录应该用什么命令？"
    echo ""
    echo -ne "请输入命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "pwd" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 pwd${NC}"
        echo -e "   pwd = print working directory"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：连接到服务器 app.example.com 的 deploy 用户"
    echo ""
    echo -e "格式：sftp 用户名@服务器"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]' | tr -s ' ')

    if [[ "$ans_lower" == *"sftp"* ]] && [[ "$ans_lower" == *"deploy"* ]] && [[ "$ans_lower" == *"app.example.com"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：sftp deploy@app.example.com"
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
        echo -e "${GREEN}║     🎉  恭喜过关！你已经掌握了 SFTP 文件传输技巧！      ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}很好！SFTP 是运维必备工具，你学得不错。"
        echo -e "        以后传文件就用 SFTP，安全又方便！"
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
        echo -e "${GREEN}【老王】${NC}没关系，SFTP 命令比较多，多练几次就记住了。"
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
