#!/bin/bash

#====================================================
# 关卡通用库函数
#====================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# 显示关卡标题
show_level_header() {
    local level_num=$1
    local level_name=$2
    clear
    echo -e "${CYAN}"
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║                                                               ║"
    printf "║           第 %02d 关: %-40s║\n" "$level_num" "$level_name"
    echo "║                                                               ║"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# 显示场景描述
show_scenario() {
    echo -e "${YELLOW}【场景描述】${NC}"
    echo -e "$1"
    echo ""
}

# 显示任务要求
show_task() {
    echo -e "${GREEN}【你的任务】${NC}"
    echo -e "$1"
    echo ""
}

# 显示命令讲解
show_command_intro() {
    echo -e "${PURPLE}【命令讲解】${NC}"
    echo -e "$1"
    echo ""
}

# 显示命令语法
show_syntax() {
    echo -e "${WHITE}【命令语法】${NC}"
    echo -e "${CYAN}$1${NC}"
    echo ""
}

# 显示示例
show_example() {
    echo -e "${BLUE}【实战示例】${NC}"
    echo -e "$1"
    echo ""
}

# 显示提示
show_hint() {
    echo -e "${YELLOW}💡 提示: $1${NC}"
    echo ""
}

# 显示分隔线
show_separator() {
    echo -e "${WHITE}════════════════════════════════════════════════════════════════${NC}"
}

# 等待用户输入
wait_input() {
    echo -ne "${CYAN}$1${NC}"
    read -r user_input
    echo "$user_input"
}

# 验证答案 - 精确匹配
check_answer_exact() {
    local user_answer="$1"
    local correct_answer="$2"

    # 去除前后空格
    user_answer=$(echo "$user_answer" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    correct_answer=$(echo "$correct_answer" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

    if [[ "$user_answer" == "$correct_answer" ]]; then
        return 0
    else
        return 1
    fi
}

# 验证答案 - 包含关键词
check_answer_contains() {
    local user_answer="$1"
    shift
    local keywords=("$@")

    for keyword in "${keywords[@]}"; do
        if [[ "$user_answer" != *"$keyword"* ]]; then
            return 1
        fi
    done
    return 0
}

# 显示成功信息
show_success() {
    echo ""
    echo -e "${GREEN}╔═══════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                       ║${NC}"
    echo -e "${GREEN}║     🎉 恭喜！任务完成！🎉            ║${NC}"
    echo -e "${GREEN}║                                       ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${YELLOW}+50 经验值${NC}"
    echo ""
}

# 显示失败信息
show_failure() {
    echo ""
    echo -e "${RED}╔═══════════════════════════════════════╗${NC}"
    echo -e "${RED}║                                       ║${NC}"
    echo -e "${RED}║     ❌ 答案不正确，再试一次！         ║${NC}"
    echo -e "${RED}║                                       ║${NC}"
    echo -e "${RED}╚═══════════════════════════════════════╝${NC}"
    echo ""
}

# 显示正确答案
show_correct_answer() {
    echo -e "${YELLOW}【正确答案】${NC}"
    echo -e "${GREEN}$1${NC}"
    echo ""
}

# 显示知识点总结
show_summary() {
    echo -e "${PURPLE}【知识点总结】${NC}"
    echo -e "$1"
    echo ""
}

# 练习模式 - 带重试
practice_with_retry() {
    local prompt="$1"
    local correct_answer="$2"
    local hint="$3"
    local max_attempts=3
    local attempt=1

    while [[ $attempt -le $max_attempts ]]; do
        echo -ne "${CYAN}$prompt${NC}"
        read -r user_answer

        if check_answer_exact "$user_answer" "$correct_answer"; then
            show_success
            return 0
        else
            show_failure
            if [[ $attempt -lt $max_attempts ]]; then
                echo -e "${YELLOW}还剩 $((max_attempts - attempt)) 次机会${NC}"
                if [[ -n "$hint" ]]; then
                    show_hint "$hint"
                fi
            fi
        fi
        ((attempt++))
    done

    show_correct_answer "$correct_answer"
    return 1
}

# 多选题模式
quiz_multiple_choice() {
    local question="$1"
    local correct="$2"
    shift 2
    local options=("$@")

    echo -e "${WHITE}【选择题】${NC}"
    echo -e "$question"
    echo ""

    local i=1
    for opt in "${options[@]}"; do
        echo -e "  ${GREEN}[$i]${NC} $opt"
        ((i++))
    done

    echo ""
    echo -ne "${CYAN}请选择 (输入数字): ${NC}"
    read -r choice

    if [[ "$choice" == "$correct" ]]; then
        echo -e "\n${GREEN}✅ 正确！${NC}"
        return 0
    else
        echo -e "\n${RED}❌ 错误！正确答案是: $correct${NC}"
        return 1
    fi
}

# 实战演练模式
practice_mode() {
    local description="$1"
    local sandbox_dir="$2"

    echo -e "${YELLOW}【实战演练模式】${NC}"
    echo -e "$description"
    echo ""
    echo -e "练习目录: ${CYAN}$sandbox_dir${NC}"
    echo -e "输入 ${GREEN}done${NC} 完成练习，输入 ${RED}exit${NC} 退出"
    echo ""

    # 进入沙盒目录
    cd "$sandbox_dir" 2>/dev/null || return 1

    while true; do
        echo -ne "${GREEN}练习> ${NC}"
        read -r cmd

        if [[ "$cmd" == "done" ]]; then
            echo -e "${GREEN}练习完成！${NC}"
            return 0
        elif [[ "$cmd" == "exit" ]]; then
            return 1
        elif [[ -n "$cmd" ]]; then
            eval "$cmd" 2>&1
        fi
    done
}

# 继续或返回
continue_or_exit() {
    echo ""
    echo -ne "${CYAN}按回车键继续学习下一关，输入 q 返回菜单: ${NC}"
    read -r choice
    if [[ "$choice" == "q" || "$choice" == "Q" ]]; then
        return 1
    fi
    return 0
}
