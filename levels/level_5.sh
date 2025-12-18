#!/bin/bash

#====================================================
# 第5关：日志分析师 - 学习 journalctl 查看日志
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境（模拟日志）
setup_sandbox() {
    SANDBOX="$DATA_DIR/level5_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建模拟日志文件供学员查看
    cat > mock_journalctl_output.txt << 'EOF'
-- Logs begin at Mon 2025-01-01 00:00:00 CST --
Dec 18 09:15:23 server systemd[1]: Started Session 42 of user admin.
Dec 18 09:20:45 server sshd[1234]: Accepted publickey for admin from 192.168.1.10
Dec 18 09:25:30 server nginx[5678]: 192.168.1.100 - "GET /api/users HTTP/1.1" 200
Dec 18 09:30:12 server nginx[5678]: 192.168.1.101 - "POST /api/login HTTP/1.1" 502
Dec 18 09:30:15 server systemd[1]: backend.service: Main process exited
Dec 18 09:40:15 server backend[9012]: [ERROR] Database connection pool exhausted
Dec 18 09:40:16 server backend[9012]: [ERROR] Failed to handle request: timeout
Dec 18 09:45:10 server backend[9012]: [ERROR] Redis connection lost
EOF

    # 创建练习脚本文件
    cat > practice_commands.txt << 'EOF'
journalctl 常用命令练习清单：
1. journalctl -n 20 --no-pager          # 查看最近20条日志
2. journalctl -u nginx --no-pager       # 查看nginx服务日志
3. journalctl --since today             # 查看今天的日志
4. journalctl -u backend -p err         # 查看backend错误日志
5. journalctl -f                        # 实时跟踪日志
EOF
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
    show_level_header 5 "日志分析师"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 实习第五天 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 今天早上刚到公司，运维组就接到了紧急故障报告。"
    echo -e "       你的师傅${GREEN}老王${NC}正在分析问题，看起来有些头疼..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，你来得正好！用户反馈网站一直出现 502 错误。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}502 错误？这是什么问题？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}502 一般是后端服务出问题了，前端服务器连不上后端。"
    echo -e "        这种情况必须查看系统日志来排查原因。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}查看日志？我们用 cat /var/log/xxx 吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}那是老方法了！现代 Linux 系统都用 ${YELLOW}journalctl${NC} 命令。"
    echo -e "        这个工具比传统的日志文件强大太多了！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}journalctl？听起来很厉害的样子..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}是的！journalctl 是 ${CYAN}systemd${NC} 的日志管理工具。"
    echo -e "        它可以查看所有系统和服务的日志，还能按时间、服务、级别过滤。"
    echo -e "        来，我手把手教你怎么用！"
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

    echo -e "${GREEN}【老王】${NC}我先给你创建一个练习环境，免得直接在生产服务器上瞎搞。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        我准备了一些模拟日志文件。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：journalctl 基本概念 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：认识 journalctl${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}首先，journalctl 是查看 systemd 管理的所有日志的工具。"
    echo -e "        它把系统和各种服务的日志都集中管理，比传统方式方便多了。"
    echo ""
    echo -e "        基本语法："
    echo -e "        ${CYAN}sudo journalctl${NC}                  查看所有日志"
    echo -e "        ${CYAN}sudo journalctl -n 数字${NC}          查看最近几条日志"
    echo -e "        ${CYAN}sudo journalctl --no-pager${NC}       不分页显示（方便复制和管道）"
    echo ""
    echo -e "        先看看我准备的模拟日志文件："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 cat mock_journalctl_output.txt 查看模拟的日志内容${NC}"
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
        if [[ "$user_cmd" == *"cat"* ]] && [[ "$user_cmd" == *"mock_journalctl_output.txt"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？这就是日志的样子。"
            echo -e "        每条日志都有时间戳、主机名、服务名和具体消息。"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：按服务过滤 -u -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：使用 -u 参数过滤服务日志${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}实际工作中，我们通常只想看某个服务的日志。"
    echo -e "        这时候用 ${CYAN}-u${NC} 参数（unit 的意思）就可以过滤。"
    echo ""
    echo -e "        比如："
    echo -e "        ${CYAN}journalctl -u nginx${NC}      查看 nginx 服务的日志"
    echo -e "        ${CYAN}journalctl -u sshd${NC}       查看 SSH 服务的日志"
    echo -e "        ${CYAN}journalctl -u backend${NC}    查看后端服务的日志"
    echo ""
    echo -e "        现在我们只看 nginx 相关的日志："
    echo -e "        使用 grep 命令从模拟日志中筛选出 nginx 的行"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：cat mock_journalctl_output.txt | grep nginx${NC}"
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
        if [[ "$user_cmd" == *"grep"* ]] && [[ "$user_cmd" == *"nginx"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}现在只显示了 nginx 相关的日志。"
            echo -e "        可以看到有个 502 错误，还有一个连接上游失败的错误。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：时间过滤 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：使用 --since 和 --until 进行时间过滤${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}日志太多的时候，我们需要指定时间范围来查找。"
    echo ""
    echo -e "        ${CYAN}--since${NC} 指定开始时间"
    echo -e "        ${CYAN}--until${NC} 指定结束时间"
    echo ""
    echo -e "        常用的时间格式："
    echo -e "        ${CYAN}--since today${NC}                        今天的日志"
    echo -e "        ${CYAN}--since \"1 hour ago\"${NC}                 最近1小时"
    echo -e "        ${CYAN}--since \"2025-12-18 09:00\"${NC}           指定开始时间"
    echo -e "        ${CYAN}--until \"2025-12-18 10:00\"${NC}           指定结束时间"
    echo -e "        ${CYAN}--since yesterday --until today${NC}      昨天的日志"
    echo ""

    echo -e "${GREEN}【老王】${NC}这些时间参数在实际的 journalctl 命令中很有用。"
    echo -e "        比如 ${CYAN}sudo journalctl -u nginx --since \"1 hour ago\"${NC}"
    echo -e "        就可以查看 nginx 最近1小时的日志。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：实时监控 -f -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：使用 -f 实时跟踪日志${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}有时候我们需要实时监控日志，就像 ${CYAN}tail -f${NC} 一样。"
    echo -e "        journalctl 的 ${CYAN}-f${NC} 参数（follow）就是干这个的。"
    echo ""
    echo -e "        使用方法："
    echo -e "        ${CYAN}journalctl -u nginx -f${NC}              实时跟踪 nginx 日志"
    echo -e "        ${CYAN}journalctl -u backend -n 20 -f${NC}      先显示最近20条，然后实时跟踪"
    echo ""
    echo -e "        ${WHITE}按 Ctrl+C 可以停止跟踪${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}这个功能特别适合调试和排查问题的时候使用。"
    echo -e "        可以一边操作系统，一边看日志的实时反应。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：优先级过滤 -p -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：使用 -p 按优先级过滤${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}日志有不同的严重级别，我们可以只看重要的。"
    echo ""
    echo -e "        ${WHITE}优先级从高到低：${NC}"
    echo -e "        ${RED}0:emerg${NC}   - 系统不可用（紧急）"
    echo -e "        ${RED}1:alert${NC}   - 必须立即采取行动"
    echo -e "        ${RED}2:crit${NC}    - 严重情况"
    echo -e "        ${YELLOW}3:err${NC}     - 错误情况"
    echo -e "        ${YELLOW}4:warning${NC} - 警告"
    echo -e "        ${WHITE}5:notice${NC}  - 正常但重要"
    echo -e "        ${WHITE}6:info${NC}    - 信息"
    echo -e "        ${WHITE}7:debug${NC}   - 调试"
    echo ""
    echo -e "        使用 ${CYAN}-p${NC} 参数过滤："
    echo -e "        ${CYAN}journalctl -u backend -p err${NC}        只看错误及以上级别"
    echo -e "        ${CYAN}journalctl -u nginx -p warning${NC}      只看警告及以上级别"
    echo ""

    echo -e "        让我们试试筛选出包含 ERROR 的日志行："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：cat mock_journalctl_output.txt | grep ERROR${NC}"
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
        if [[ "$user_cmd" == *"grep"* ]] && [[ "$user_cmd" == *"ERROR"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}看到了吧，backend 服务有多个错误。"
            echo -e "        数据库连接池耗尽、请求超时、Redis 连接丢失。"
            echo -e "        这些错误就是导致 502 的根本原因！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：组合使用 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：综合运用${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在你已经学会了 journalctl 的各种用法。"
    echo -e "        实际工作中，我们会把这些参数组合起来用："
    echo ""
    echo -e "        ${CYAN}sudo journalctl -u nginx -n 100 --no-pager${NC}"
    echo -e "        查看 nginx 最近 100 条日志，不分页显示"
    echo ""
    echo -e "        ${CYAN}sudo journalctl -u backend --since today -p err${NC}"
    echo -e "        查看 backend 今天的错误日志"
    echo ""
    echo -e "        ${CYAN}sudo journalctl -u sshd --since \"1 hour ago\" -f${NC}"
    echo -e "        查看 sshd 最近1小时的日志并实时跟踪"
    echo ""

    echo -e "${GREEN}【老王】${NC}还有一个常用技巧：journalctl 结合 grep"
    echo -e "        ${CYAN}sudo journalctl -u backend --no-pager | grep -i connection${NC}"
    echo -e "        搜索所有包含 'connection' 的日志（忽略大小写）"
    echo ""

    echo -e "        来，你试试看练习命令列表："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：cat practice_commands.txt${NC}"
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
        if [[ "$user_cmd" == *"cat"* ]] && [[ "$user_cmd" == *"practice_commands.txt"* ]]; then
            echo -e "${GREEN}【老王】${NC}这些都是常用的命令组合，记住了就能应付大部分场景。"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下 journalctl 的核心用法："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心工具：${NC}journalctl - systemd 的日志管理工具               ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【基本用法】${NC}"
    echo ""
    echo -e "  ${CYAN}journalctl${NC}                查看所有日志"
    echo -e "  ${CYAN}journalctl -n 50${NC}          查看最近 50 条"
    echo -e "  ${CYAN}journalctl -r${NC}             反向显示（最新的在最上面）"
    echo -e "  ${CYAN}journalctl --no-pager${NC}     不分页，直接输出"
    echo ""

    echo -e "${YELLOW}【按服务过滤（-u 参数）】${NC}"
    echo ""
    echo -e "  ${CYAN}journalctl -u nginx${NC}       查看 nginx 服务日志"
    echo -e "  ${CYAN}journalctl -u sshd${NC}        查看 SSH 服务日志"
    echo -e "  ${CYAN}journalctl -u backend${NC}     查看后端服务日志"
    echo ""

    echo -e "${YELLOW}【时间过滤】${NC}"
    echo ""
    echo -e "  ${CYAN}--since today${NC}                        今天的日志"
    echo -e "  ${CYAN}--since \"1 hour ago\"${NC}                 最近 1 小时"
    echo -e "  ${CYAN}--since \"2025-12-18 09:00\"${NC}           指定开始时间"
    echo -e "  ${CYAN}--until \"2025-12-18 10:00\"${NC}           指定结束时间"
    echo -e "  ${CYAN}--since yesterday --until today${NC}      昨天的日志"
    echo ""

    echo -e "${YELLOW}【实时监控（-f 参数）】${NC}"
    echo ""
    echo -e "  ${CYAN}journalctl -u nginx -f${NC}              实时跟踪 nginx 日志"
    echo -e "  ${CYAN}journalctl -u backend -n 20 -f${NC}      显示最近 20 条并跟踪"
    echo -e "  按 ${CYAN}Ctrl+C${NC} 停止跟踪"
    echo ""

    echo -e "${YELLOW}【按优先级过滤（-p 参数）】${NC}"
    echo ""
    echo -e "  优先级（从高到低）："
    echo -e "  ${RED}emerg → alert → crit${NC} → ${YELLOW}err → warning${NC} → ${WHITE}notice → info → debug${NC}"
    echo ""
    echo -e "  ${CYAN}journalctl -u backend -p err${NC}        只看错误及以上级别"
    echo -e "  ${CYAN}journalctl -u nginx -p warning${NC}      只看警告及以上级别"
    echo ""

    echo -e "${YELLOW}【组合使用 grep】${NC}"
    echo ""
    echo -e "  ${CYAN}journalctl -u backend --no-pager | grep ERROR${NC}"
    echo -e "  ${CYAN}journalctl --since today --no-pager | grep -i failed${NC}"
    echo -e "  ${CYAN}journalctl -u nginx --no-pager | grep --color=auto \"502\"${NC}"
    echo ""

    echo -e "${YELLOW}【常用组合命令】${NC}"
    echo ""
    echo -e "  ${CYAN}sudo journalctl -u nginx -n 100 --no-pager${NC}"
    echo -e "  ${CYAN}sudo journalctl -u backend --since today -p err${NC}"
    echo -e "  ${CYAN}sudo journalctl -u sshd --since \"1 hour ago\" -f${NC}"
    echo ""

    echo -e "${YELLOW}【实战技巧】${NC}"
    echo ""
    echo -e "  ${RED}✓${NC} 使用 ${CYAN}--no-pager${NC} 方便复制和使用管道"
    echo -e "  ${RED}✓${NC} ${CYAN}-f${NC} 实时监控适合调试和排查问题"
    echo -e "  ${RED}✓${NC} 优先级过滤可以快速定位严重问题"
    echo -e "  ${RED}✓${NC} 时间过滤可以缩小排查范围"
    echo -e "  ${RED}✓${NC} 结合 grep 可以精确搜索关键词"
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
    echo -e "journalctl 是什么系统的日志管理工具？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} syslog"
    echo -e "  ${GREEN}[B]${NC} systemd"
    echo -e "  ${GREEN}[C]${NC} rsyslog"
    echo -e "  ${GREEN}[D]${NC} logrotate"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   journalctl 是 systemd 的日志管理工具"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "命令 ${CYAN}journalctl -u nginx${NC} 中的 ${CYAN}-u${NC} 参数表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} user（用户）"
    echo -e "  ${GREEN}[B]${NC} unit（服务单元）"
    echo -e "  ${GREEN}[C]${NC} update（更新）"
    echo -e "  ${GREEN}[D]${NC} unique（唯一）"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -u 表示 unit，用于指定服务单元"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何查看最近 100 条日志？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} journalctl -l 100"
    echo -e "  ${GREEN}[B]${NC} journalctl -n 100"
    echo -e "  ${GREEN}[C]${NC} journalctl --limit 100"
    echo -e "  ${GREEN}[D]${NC} journalctl --count 100"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -n 参数用于指定显示的日志条数"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何实时跟踪 backend 服务的日志（类似 tail -f）？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} journalctl -u backend -t"
    echo -e "  ${GREEN}[B]${NC} journalctl -u backend -w"
    echo -e "  ${GREEN}[C]${NC} journalctl -u backend -f"
    echo -e "  ${GREEN}[D]${NC} journalctl -u backend --tail"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   -f 参数可以实时跟踪日志输出"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何查看今天的日志？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} journalctl --date today"
    echo -e "  ${GREEN}[B]${NC} journalctl --since today"
    echo -e "  ${GREEN}[C]${NC} journalctl --from today"
    echo -e "  ${GREEN}[D]${NC} journalctl --time today"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   --since today 可以查看今天的日志"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "日志优先级从高到低，哪个是正确的顺序？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} debug → info → warning → err"
    echo -e "  ${GREEN}[B]${NC} info → warning → err → crit"
    echo -e "  ${GREEN}[C]${NC} emerg → crit → err → warning"
    echo -e "  ${GREEN}[D]${NC} warning → err → alert → emerg"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   优先级从高到低：emerg → alert → crit → err → warning → notice → info → debug"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看 sshd 服务只包含错误级别及以上的日志，应该使用什么参数？"
    echo ""
    echo -e "命令格式：journalctl -u sshd ______ err"
    echo ""
    echo -ne "请填写空格处的参数（只填参数，如 -x）: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "-p" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 journalctl -u sshd -p err${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -p${NC}"
        echo -e "   -p 参数用于按优先级过滤日志"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：查看 nginx 服务在 2025-12-18 的 12:00 到 13:00 之间的所有日志，"
    echo -e "不分页输出，并用 grep 搜索包含 502 的记录。"
    echo ""
    echo -e "提示：需要使用 sudo、-u、--since、--until、--no-pager 和管道 grep"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -s ' ')

    # 检查命令的各个必要部分
    if [[ "$clean_ans" == *"sudo"* ]] && \
       [[ "$clean_ans" == *"journalctl"* ]] && \
       [[ "$clean_ans" == *"-u nginx"* || "$clean_ans" == *"-u"*"nginx"* ]] && \
       [[ "$clean_ans" == *"--since"* ]] && \
       [[ "$clean_ans" == *"12:00"* ]] && \
       [[ "$clean_ans" == *"--until"* ]] && \
       [[ "$clean_ans" == *"13:00"* ]] && \
       [[ "$clean_ans" == *"--no-pager"* ]] && \
       [[ "$clean_ans" == *"|"* ]] && \
       [[ "$clean_ans" == *"grep"* ]] && \
       [[ "$clean_ans" == *"502"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：sudo journalctl -u nginx --since \"2025-12-18 12:00\" --until \"2025-12-18 13:00\" --no-pager | grep 502"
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
        echo -e "${GREEN}║     恭喜过关！你已经掌握了 journalctl 日志分析技巧！     ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错嘛小伙子，journalctl 用得很溜了！"
        echo -e "        现在你可以独立排查日志问题了，这是运维的核心技能。"
        echo ""
        cleanup_sandbox
        echo -ne "${CYAN}按回车键返回...${NC}"
        read -r
        return 0
    else
        echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}║     还需要再练习一下，建议重新学习本关卡             ║${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}没关系，journalctl 参数比较多，多练几遍就熟了。要不要再来一遍？"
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
