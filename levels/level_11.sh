#!/bin/bash

#====================================================
# 第11关：防火墙守卫 - 学习 firewall-cmd 命令
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level11_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建模拟防火墙规则文件
    mkdir -p firewall_config
    echo "22/tcp 80/tcp 443/tcp" > firewall_config/current_ports.txt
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
    show_level_header 11 "防火墙守卫"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 服务部署遇阻 】                         ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 你们团队刚刚部署了一个 Elasticsearch 服务。"
    echo -e "       但是测试人员反馈无法访问 9200 端口。${GREEN}老王${NC}让你来排查问题..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，听说你昨天部署的 Elasticsearch 访问不了？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}是的师傅，服务启动正常，9200 端口也在监听，但外部就是连不上。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，典型的新手问题！你检查过${YELLOW}防火墙${NC}了吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}防火墙？我以为服务启动就能用了..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}在生产环境，服务器默认都开着防火墙保护。"
    echo -e "        即使服务在监听端口，防火墙不放行，外部也访问不到。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}原来如此！那怎么开放端口呢？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}CentOS 用的是 ${YELLOW}firewalld${NC} 防火墙，管理命令是 ${CYAN}firewall-cmd${NC}。"
    echo -e "        这是运维必备技能，来，我手把手教你！"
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

    echo -e "${GREEN}【老王】${NC}我先给你准备一个练习环境。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：理解防火墙状态 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：了解防火墙基本概念${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}先来了解一下 ${CYAN}firewalld${NC} 的工作原理。"
    echo ""
    echo -e "        ${WHITE}firewalld${NC} 是 CentOS/RHEL 7+ 的默认防火墙管理工具。"
    echo ""
    echo -e "        ${YELLOW}核心概念：${NC}"
    echo -e "        • ${CYAN}运行时配置${NC} - 立即生效，但重启后失效"
    echo -e "        • ${CYAN}永久配置${NC}   - 需要 reload，但重启后仍有效"
    echo -e "        • ${CYAN}区域(Zone)${NC}  - 不同的安全策略集合"
    echo ""
    echo -e "        ${WHITE}在生产环境，我们通常使用${YELLOW}永久配置${NC}。${NC}"
    echo ""
    echo -e "        查看防火墙状态的命令是："
    echo -e "        ${CYAN}systemctl status firewalld${NC}"
    echo ""
    echo -e "        你可以试试其他命令，比如查看当前开放的端口等。"
    echo -e "        ${WHITE}(输入 hint 可获取提示)${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：可以尝试 systemctl status firewalld 或其他命令${NC}"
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
        if [[ "$user_cmd" == *"systemctl"* ]] || [[ "$user_cmd" == *"firewall"* ]]; then
            echo -e "${GREEN}【老王】${NC}很好！你在尝试了解防火墙状态。继续吧。${NC}"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(继续自由探索，或按回车进入下一步)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：开放端口 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：开放端口${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在我们要开放 ${YELLOW}9200${NC} 端口，使用 TCP 协议。"
    echo ""
    echo -e "        ${WHITE}命令格式：${NC}"
    echo -e "        ${CYAN}firewall-cmd --permanent --add-port=端口号/协议${NC}"
    echo ""
    echo -e "        ${WHITE}参数说明：${NC}"
    echo -e "        • ${CYAN}--permanent${NC}  表示永久配置"
    echo -e "        • ${CYAN}--add-port${NC}   添加端口"
    echo -e "        • ${CYAN}/tcp${NC}         指定 TCP 协议（也可以是 /udp）"
    echo ""
    echo -e "        对于 Elasticsearch 的 9200 端口，命令就是："
    echo -e "        ${CYAN}firewall-cmd --permanent --add-port=9200/tcp${NC}"
    echo ""
    echo -e "        你来试试输入这个命令："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：firewall-cmd --permanent --add-port=9200/tcp${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        # 模拟防火墙命令
        if [[ "$user_cmd" == *"firewall-cmd"* ]] && [[ "$user_cmd" == *"--add-port=9200/tcp"* ]]; then
            echo "success"
        else
            eval "$user_cmd" 2>&1
        fi
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        # 去除引号差异，统一比较
        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"firewall-cmd"* ]] && [[ "$clean_cmd" == *"--permanent"* ]] && [[ "$clean_cmd" == *"--add-port=9200/tcp"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}正确！${NC}看到 success 了吧？说明端口添加成功。"
            echo -e "        但是注意，这时候配置还没生效！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：重载配置 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：重载配置使其生效${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}刚才我们用了 ${CYAN}--permanent${NC} 参数，这是永久配置。"
    echo ""
    echo -e "        ${YELLOW}重要概念：${NC}永久配置需要 ${CYAN}reload${NC} 才能生效！"
    echo ""
    echo -e "        ${WHITE}重载命令：${NC}"
    echo -e "        ${CYAN}firewall-cmd --reload${NC}"
    echo ""
    echo -e "        这个命令会重新加载防火墙配置，使我们刚才的修改生效。"
    echo ""
    echo -e "        你来执行这个命令："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：firewall-cmd --reload${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        # 模拟防火墙命令
        if [[ "$user_cmd" == *"firewall-cmd"* ]] && [[ "$user_cmd" == *"--reload"* ]]; then
            echo "success"
        else
            eval "$user_cmd" 2>&1
        fi
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"firewall-cmd"* ]] && [[ "$user_cmd" == *"--reload"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}配置已经重载，现在 9200 端口应该开放了。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：验证端口 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：验证端口是否开放${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}配置完成后，一定要验证！做运维要有这个习惯。"
    echo ""
    echo -e "        ${WHITE}查询端口是否开放：${NC}"
    echo -e "        ${CYAN}firewall-cmd --query-port=9200/tcp${NC}"
    echo ""
    echo -e "        如果返回 ${GREEN}yes${NC}，说明端口已开放。"
    echo -e "        如果返回 ${RED}no${NC}，说明端口未开放。"
    echo ""
    echo -e "        你来验证一下 9200 端口："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：firewall-cmd --query-port=9200/tcp${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        # 模拟防火墙命令
        if [[ "$user_cmd" == *"firewall-cmd"* ]] && [[ "$user_cmd" == *"--query-port=9200/tcp"* ]]; then
            echo "yes"
        else
            eval "$user_cmd" 2>&1
        fi
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"firewall-cmd"* ]] && [[ "$user_cmd" == *"--query-port"* ]] && [[ "$user_cmd" == *"9200"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}太棒了！${NC}返回 yes，说明 9200 端口已经成功开放。"
            echo -e "        现在外部就可以访问你的 Elasticsearch 服务了！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：查看所有端口 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：查看所有开放的端口${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}最后，我教你一个很有用的命令，查看所有开放的端口。"
    echo ""
    echo -e "        ${WHITE}列出所有开放的端口：${NC}"
    echo -e "        ${CYAN}firewall-cmd --list-ports${NC}"
    echo ""
    echo -e "        这个命令可以让你一眼看到防火墙开放了哪些端口。"
    echo -e "        定期检查开放的端口是个好习惯，有助于发现安全隐患。"
    echo ""
    echo -e "        你可以继续自由尝试各种命令："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：firewall-cmd --list-ports 可以查看所有端口${NC}"
            continue
        fi

        if [[ "$user_cmd" == "next" || "$user_cmd" == "下一步" ]]; then
            break
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        # 模拟防火墙命令
        if [[ "$user_cmd" == *"firewall-cmd"* ]] && [[ "$user_cmd" == *"--list-ports"* ]]; then
            echo "22/tcp 80/tcp 443/tcp 9200/tcp"
        else
            eval "$user_cmd" 2>&1
        fi
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""
    done

    echo -e "${GREEN}【老王】${NC}不错！你已经掌握了防火墙端口管理的基本操作。"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下防火墙管理的核心知识："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}防火墙端口管理四步曲${NC}                                    ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【第一步】查看防火墙状态${NC}"
    echo -e "  ${CYAN}systemctl status firewalld${NC}"
    echo -e "  确认防火墙服务是否运行"
    echo ""

    echo -e "${YELLOW}【第二步】开放端口（永久配置）${NC}"
    echo -e "  ${CYAN}firewall-cmd --permanent --add-port=9200/tcp${NC}"
    echo -e "  • --permanent 表示永久配置"
    echo -e "  • --add-port 添加端口"
    echo -e "  • /tcp 指定协议（也可以是 /udp）"
    echo ""

    echo -e "${YELLOW}【第三步】重载配置使其生效${NC}"
    echo -e "  ${CYAN}firewall-cmd --reload${NC}"
    echo -e "  永久配置必须 reload 才能生效"
    echo ""

    echo -e "${YELLOW}【第四步】验证端口是否开放${NC}"
    echo -e "  ${CYAN}firewall-cmd --query-port=9200/tcp${NC}"
    echo -e "  返回 yes 表示已开放，no 表示未开放"
    echo ""

    echo -e "${YELLOW}【其他常用命令】${NC}"
    echo ""
    echo -e "  ${CYAN}firewall-cmd --list-ports${NC}"
    echo -e "  列出所有开放的端口"
    echo ""
    echo -e "  ${CYAN}firewall-cmd --list-all${NC}"
    echo -e "  查看所有防火墙规则"
    echo ""
    echo -e "  ${CYAN}firewall-cmd --permanent --remove-port=9200/tcp${NC}"
    echo -e "  移除端口（记得 reload）"
    echo ""
    echo -e "  ${CYAN}firewall-cmd --permanent --add-service=http${NC}"
    echo -e "  添加服务（如 http, https, mysql 等）"
    echo ""

    echo -e "${YELLOW}【运行时 vs 永久配置】${NC}"
    echo ""
    echo -e "  ${WHITE}不加 --permanent：${NC}"
    echo -e "  • 立即生效，无需 reload"
    echo -e "  • 重启后失效"
    echo -e "  • 适合临时测试"
    echo ""
    echo -e "  ${WHITE}加 --permanent：${NC}"
    echo -e "  • 需要 reload 才生效"
    echo -e "  • 重启后仍有效"
    echo -e "  • ${GREEN}生产环境推荐${NC}"
    echo ""

    echo -e "${YELLOW}【安全提醒】${NC}"
    echo ""
    echo -e "  ${RED}⚠️  只开放必要的端口${NC}"
    echo -e "  ${RED}⚠️  定期审计开放的端口（--list-ports）${NC}"
    echo -e "  ${RED}⚠️  考虑使用白名单限制来源 IP${NC}"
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
    echo -e "${CYAN}firewall-cmd${NC} 中的 ${CYAN}--permanent${NC} 参数的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 立即生效但重启失效"
    echo -e "  ${GREEN}[B]${NC} 临时配置，测试用"
    echo -e "  ${GREEN}[C]${NC} 永久配置，重启后仍有效"
    echo -e "  ${GREEN}[D]${NC} 强制执行命令"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   --permanent 表示永久配置，重启后仍然有效"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "添加永久端口配置后，需要执行什么命令使其生效？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} systemctl restart firewalld"
    echo -e "  ${GREEN}[B]${NC} firewall-cmd --reload"
    echo -e "  ${GREEN}[C]${NC} firewall-cmd --restart"
    echo -e "  ${GREEN}[D]${NC} service firewalld reload"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   firewall-cmd --reload 重载配置使其生效"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "端口号后面的 ${CYAN}/tcp${NC} 表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 端口类型"
    echo -e "  ${GREEN}[B]${NC} 传输控制协议"
    echo -e "  ${GREEN}[C]${NC} 指定使用 TCP 协议"
    echo -e "  ${GREEN}[D]${NC} TCP 服务"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   /tcp 指定使用 TCP 协议，也可以是 /udp"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何查看所有已开放的端口？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} firewall-cmd --show-ports"
    echo -e "  ${GREEN}[B]${NC} firewall-cmd --list-ports"
    echo -e "  ${GREEN}[C]${NC} firewall-cmd --get-ports"
    echo -e "  ${GREEN}[D]${NC} firewall-cmd --display-ports"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   firewall-cmd --list-ports 列出所有开放的端口"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何验证端口 3306 是否已开放？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} firewall-cmd --check-port=3306/tcp"
    echo -e "  ${GREEN}[B]${NC} firewall-cmd --test-port=3306/tcp"
    echo -e "  ${GREEN}[C]${NC} firewall-cmd --query-port=3306/tcp"
    echo -e "  ${GREEN}[D]${NC} firewall-cmd --verify-port=3306/tcp"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   firewall-cmd --query-port=端口/协议 用于查询端口状态"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要永久开放 8080 端口（TCP），应该使用什么命令？"
    echo ""
    echo -e "firewall-cmd __________ --add-port=8080/tcp"
    echo ""
    echo -ne "请填写空格处的参数: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "--permanent" ]] || [[ "$ans_lower" == "permanent" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 firewall-cmd --permanent --add-port=8080/tcp${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 --permanent${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要移除 9200/tcp 端口（永久），应该使用什么参数？"
    echo ""
    echo -e "firewall-cmd --permanent __________ 9200/tcp"
    echo ""
    echo -ne "请填写空格处的参数: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "--remove-port=" ]] || [[ "$ans_lower" == "--remove-port" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 --remove-port=${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整的四步操作流程（只写关键命令）："
    echo -e "开放 ${YELLOW}3306${NC} 端口（MySQL），验证是否生效"
    echo ""
    echo -e "步骤1: 开放端口"
    echo -ne "命令1: "
    read -r cmd1
    echo ""
    echo -e "步骤2: 重载配置"
    echo -ne "命令2: "
    read -r cmd2
    echo ""

    clean_cmd1=$(echo "$cmd1" | tr -d '"' | tr -d "'" | tr -s ' ')
    clean_cmd2=$(echo "$cmd2" | tr -d '"' | tr -d "'" | tr -s ' ')

    local cmd1_correct=0
    local cmd2_correct=0

    if [[ "$clean_cmd1" == *"firewall-cmd"* ]] && [[ "$clean_cmd1" == *"--permanent"* ]] && [[ "$clean_cmd1" == *"--add-port=3306/tcp"* ]]; then
        cmd1_correct=1
    fi

    if [[ "$clean_cmd2" == *"firewall-cmd"* ]] && [[ "$clean_cmd2" == *"--reload"* ]]; then
        cmd2_correct=1
    fi

    if [[ $cmd1_correct -eq 1 ]] && [[ $cmd2_correct -eq 1 ]]; then
        echo -e "${GREEN}✅ 正确！你已经掌握了完整的操作流程${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 部分错误${NC}"
        echo -e "参考答案："
        echo -e "  命令1: firewall-cmd --permanent --add-port=3306/tcp"
        echo -e "  命令2: firewall-cmd --reload"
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
        echo -e "${GREEN}║     🎉  恭喜过关！你已经掌握了防火墙管理技巧！          ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错！防火墙管理是运维基本功，你掌握得很好。"
        echo -e "        以后部署服务，别忘了检查防火墙哦！"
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
        echo -e "${GREEN}【老王】${NC}没关系，防火墙命令需要多练习。要不要再来一遍？"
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
