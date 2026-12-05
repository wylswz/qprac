.DEFAULT_GOAL := help

QUINT ?= quint
BACKEND ?= typescript
SAMPLES ?= 200

TEMPLATES := $(wildcard week*/*.template.qnt)

WEEK1_FILE := week01/ex01_basics.qnt
WEEK2_FILE := week02/ex02_collections.qnt
WEEK3_FILE := week03/ex03_ledger.qnt
WEEK4_FILE := week04/ex04_mutex.qnt
WEEK5_FILE := week05/ping_pong.qnt
WEEK6_FILE := week06/ping_pong_cue.qnt
WEEK7_FILE := week07/ping_pong_micro.qnt
WEEK8_FILE := week08/two_phase_commit.qnt
WEEK9_FILE := week09/two_phase_commit_full.qnt
WEEK10_FILE := week10/two_phase_commit_ext.qnt

.PHONY: help start reset check typecheck test week01 week02 week03 week04 week04-witness week05 week06 week07 week08 week09 week10 choreo-setup

help: ## 显示可用 Make 命令
	@echo "Quint & Choreo 10 周课程练习 Makefile"
	@echo "工作流: make start -> 阅读 weekXX/README.md -> 编辑对应 .qnt -> make weekXX"
	@echo "第 5-10 周需先运行一次 make choreo-setup 下载 Choreo 库"
	@echo ""
	@grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

start: ## 从 *.template.qnt 复制生成练习文件（不覆盖已有文件，且不会被 git 追踪）
	@for tpl in $(TEMPLATES); do \
		dst=$${tpl%.template.qnt}.qnt; \
		if [ -f "$$dst" ]; then \
			echo "[跳过] $$dst 已存在"; \
		else \
			cp "$$tpl" "$$dst"; \
			echo "[创建] $$dst (来自 $$tpl)"; \
		fi; \
	done

reset: ## 重置指定周次的练习文件（用法: make reset WEEK=week01）
	@if [ -z "$(WEEK)" ]; then \
		echo "请指定周次，例如: make reset WEEK=week01"; \
		exit 1; \
	fi
	@for tpl in $(WEEK)/*.template.qnt; do \
		if [ -f "$$tpl" ]; then \
			dst=$${tpl%.template.qnt}.qnt; \
			cp "$$tpl" "$$dst"; \
			echo "[重置] $$dst"; \
		else \
			echo "未在 $(WEEK) 中找到模板文件"; \
			exit 1; \
		fi; \
	done

check: typecheck test ## 运行第 1-4 周的类型检查与单元测试

typecheck: ## 对第 1-4 周练习文件执行类型检查
	@test -f $(WEEK1_FILE) || (echo "请先运行 make start 生成练习文件" && exit 1)
	$(QUINT) typecheck $(WEEK1_FILE)
	$(QUINT) typecheck $(WEEK2_FILE)
	$(QUINT) typecheck $(WEEK3_FILE)
	$(QUINT) typecheck $(WEEK4_FILE)

test: ## 运行第 1、2、4 周的 quint test 单元测试
	@test -f $(WEEK1_FILE) || (echo "请先运行 make start 生成练习文件" && exit 1)
	$(QUINT) test --backend=$(BACKEND) $(WEEK1_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK2_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK4_FILE)

week01: ## 运行 Week 1 类型检查与单元测试
	@test -f $(WEEK1_FILE) || (echo "请先运行 make start 生成 $(WEEK1_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK1_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK1_FILE)

week02: ## 运行 Week 2 类型检查与单元测试
	@test -f $(WEEK2_FILE) || (echo "请先运行 make start 生成 $(WEEK2_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK2_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK2_FILE)

week03: ## 运行 Week 3 类型检查与不变量验证（完成 TODO 前会报错）
	@test -f $(WEEK3_FILE) || (echo "请先运行 make start 生成 $(WEEK3_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK3_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex03_ledger --invariant=totalSupplyConserved --max-samples=$(SAMPLES) $(WEEK3_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex03_ledger --invariant=noNegativeBalance --max-samples=$(SAMPLES) $(WEEK3_FILE)

week04: ## 运行 Week 4 互斥锁测试与安全不变量验证
	@test -f $(WEEK4_FILE) || (echo "请先运行 make start 生成 $(WEEK4_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK4_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK4_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex04_mutex --invariant=mutualExclusion --max-samples=$(SAMPLES) $(WEEK4_FILE)

week04-witness: ## 运行 Week 4 可达性见证（预期找到反例以证明能进入临界区）
	@test -f $(WEEK4_FILE) || (echo "请先运行 make start 生成 $(WEEK4_FILE)" && exit 1)
	$(QUINT) run --backend=$(BACKEND) --main=ex04_mutex --invariant=canEnterCSWitness --max-samples=$(SAMPLES) $(WEEK4_FILE)

week05: ## 运行 Week 5 Choreo Ping-Pong 骨架验证
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK5_FILE) || (echo "请先运行 make start 生成 $(WEEK5_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK5_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK5_FILE)

week06: ## 运行 Week 6 choreo::cue Ping-Pong 验证
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK6_FILE) || (echo "请先运行 make start 生成 $(WEEK6_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK6_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK6_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ping_pong_cue --invariant=maxCountInvariant --max-samples=$(SAMPLES) $(WEEK6_FILE)

week07: ## 运行 Week 7 step_micro 与可达性测试
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK7_FILE) || (echo "请先运行 make start 生成 $(WEEK7_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK7_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK7_FILE)

week08: ## 运行 Week 8 2PC 正常提交路径验证
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK8_FILE) || (echo "请先运行 make start 生成 $(WEEK8_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK8_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK8_FILE)

week09: ## 运行 Week 9 2PC 全量协议与一致性不变量验证
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK9_FILE) || (echo "请先运行 make start 生成 $(WEEK9_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK9_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=two_phase_commit_full --invariant=consistency --max-samples=$(SAMPLES) $(WEEK9_FILE)

week10: ## 运行 Week 10 自定义 Effect 与全局审计日志验证
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK10_FILE) || (echo "请先运行 make start 生成 $(WEEK10_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK10_FILE)
	$(QUINT) test --backend=$(BACKEND) $(WEEK10_FILE)

choreo-setup: ## 下载第 5-10 周所需的 Choreo 库文件到 week05/choreo_lib/
	mkdir -p week05/choreo_lib/spells
	curl -fsSL -o week05/choreo_lib/choreo.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/choreo.qnt
	curl -fsSL -o week05/choreo_lib/template.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/template.qnt
	curl -fsSL -o week05/choreo_lib/spells/basicSpells.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/spells/basicSpells.qnt
	curl -fsSL -o week05/choreo_lib/spells/rareSpells.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/spells/rareSpells.qnt
	@echo "Choreo 库文件已下载至 week05/choreo_lib/"
