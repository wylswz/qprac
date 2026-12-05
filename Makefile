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

.PHONY: help start reset check typecheck test \
	week01 week01-challenge week02 week02-challenge week03 week03-challenge \
	week04 week04-witness week04-challenge week05 week05-challenge \
	week06 week06-challenge week07 week07-challenge week08 week08-challenge \
	week09 week09-challenge week10 week10-challenge choreo-setup

help: ## 显示可用 Make 命令
	@echo "Quint & Choreo 10 周课程练习 Makefile"
	@echo "工作流: make start -> 阅读 weekXX/README.md -> 编辑对应 .qnt -> make weekXX -> make weekXX-challenge"
	@echo "第 5-10 周需先运行一次 make choreo-setup 下载 Choreo 库"
	@echo ""
	@grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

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

check: typecheck test ## 运行第 1-4 周的类型检查与基础单元测试

typecheck: ## 对第 1-4 周练习文件执行类型检查
	@test -f $(WEEK1_FILE) || (echo "请先运行 make start 生成练习文件" && exit 1)
	$(QUINT) typecheck $(WEEK1_FILE)
	$(QUINT) typecheck $(WEEK2_FILE)
	$(QUINT) typecheck $(WEEK3_FILE)
	$(QUINT) typecheck $(WEEK4_FILE)

test: ## 运行第 1、2、4 周的基础单元测试
	@test -f $(WEEK1_FILE) || (echo "请先运行 make start 生成练习文件" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK1_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK2_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK4_FILE)

week01: ## 检查 Week 1 基础题
	@test -f $(WEEK1_FILE) || (echo "请先运行 make start 生成 $(WEEK1_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK1_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK1_FILE)

week01-challenge: ## 检查 Week 1 挑战题
	@test -f $(WEEK1_FILE) || (echo "请先运行 make start 生成 $(WEEK1_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK1_FILE)

week02: ## 检查 Week 2 基础题
	@test -f $(WEEK2_FILE) || (echo "请先运行 make start 生成 $(WEEK2_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK2_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK2_FILE)

week02-challenge: ## 检查 Week 2 挑战题
	@test -f $(WEEK2_FILE) || (echo "请先运行 make start 生成 $(WEEK2_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK2_FILE)

week03: ## 检查 Week 3 基础题
	@test -f $(WEEK3_FILE) || (echo "请先运行 make start 生成 $(WEEK3_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK3_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex03_ledger --invariant=totalSupplyConserved --max-samples=$(SAMPLES) $(WEEK3_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex03_ledger --invariant=noNegativeBalance --max-samples=$(SAMPLES) $(WEEK3_FILE)

week03-challenge: ## 检查 Week 3 挑战题
	@test -f $(WEEK3_FILE) || (echo "请先运行 make start 生成 $(WEEK3_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK3_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex03_ledger --invariant=maxBalanceBounded --max-samples=$(SAMPLES) $(WEEK3_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex03_ledger --invariant=totalSupplyNonIncreasing --max-samples=$(SAMPLES) $(WEEK3_FILE)

week04: ## 检查 Week 4 基础题
	@test -f $(WEEK4_FILE) || (echo "请先运行 make start 生成 $(WEEK4_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK4_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK4_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex04_mutex --invariant=mutualExclusion --max-samples=$(SAMPLES) $(WEEK4_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ex04_mutex --invariant=lockConsistency --max-samples=$(SAMPLES) $(WEEK4_FILE)

week04-witness: ## 运行 Week 4 可达性见证（预期找到反例以证明能进入临界区）
	@test -f $(WEEK4_FILE) || (echo "请先运行 make start 生成 $(WEEK4_FILE)" && exit 1)
	$(QUINT) run --backend=$(BACKEND) --main=ex04_mutex --invariant=canEnterCSWitness --max-samples=$(SAMPLES) $(WEEK4_FILE)

week04-challenge: ## 检查 Week 4 挑战题
	@test -f $(WEEK4_FILE) || (echo "请先运行 make start 生成 $(WEEK4_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK4_FILE)

week05: ## 检查 Week 5 基础题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK5_FILE) || (echo "请先运行 make start 生成 $(WEEK5_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK5_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK5_FILE)

week05-challenge: ## 检查 Week 5 挑战题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK5_FILE) || (echo "请先运行 make start 生成 $(WEEK5_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK5_FILE)

week06: ## 检查 Week 6 基础题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK6_FILE) || (echo "请先运行 make start 生成 $(WEEK6_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK6_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK6_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ping_pong_cue --invariant=maxCountInvariant --max-samples=$(SAMPLES) $(WEEK6_FILE)

week06-challenge: ## 检查 Week 6 挑战题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK6_FILE) || (echo "请先运行 make start 生成 $(WEEK6_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK6_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=ping_pong_cue --invariant=countDiffBounded --max-samples=$(SAMPLES) $(WEEK6_FILE)

week07: ## 检查 Week 7 基础题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK7_FILE) || (echo "请先运行 make start 生成 $(WEEK7_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK7_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK7_FILE)

week07-challenge: ## 检查 Week 7 挑战题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK7_FILE) || (echo "请先运行 make start 生成 $(WEEK7_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK7_FILE)

week08: ## 检查 Week 8 基础题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK8_FILE) || (echo "请先运行 make start 生成 $(WEEK8_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK8_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK8_FILE)

week08-challenge: ## 检查 Week 8 挑战题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK8_FILE) || (echo "请先运行 make start 生成 $(WEEK8_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK8_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=two_phase_commit --invariant=commitRequiresAllPreparedOrCommitted --max-samples=$(SAMPLES) $(WEEK8_FILE)

week09: ## 检查 Week 9 基础题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK9_FILE) || (echo "请先运行 make start 生成 $(WEEK9_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK9_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=two_phase_commit_full --invariant=consistency --max-samples=$(SAMPLES) $(WEEK9_FILE)

week09-challenge: ## 检查 Week 9 挑战题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK9_FILE) || (echo "请先运行 make start 生成 $(WEEK9_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK9_FILE)
	$(QUINT) run --backend=$(BACKEND) --main=two_phase_commit_full --invariant=validity --max-samples=$(SAMPLES) $(WEEK9_FILE)

week10: ## 检查 Week 10 基础题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK10_FILE) || (echo "请先运行 make start 生成 $(WEEK10_FILE)" && exit 1)
	$(QUINT) typecheck $(WEEK10_FILE)
	$(QUINT) test --backend=$(BACKEND) --match=basic $(WEEK10_FILE)

week10-challenge: ## 检查 Week 10 挑战题
	@test -f week05/choreo_lib/choreo.qnt || (echo "请先运行 make choreo-setup" && exit 1)
	@test -f $(WEEK10_FILE) || (echo "请先运行 make start 生成 $(WEEK10_FILE)" && exit 1)
	$(QUINT) test --backend=$(BACKEND) --match=challenge $(WEEK10_FILE)

choreo-setup: ## 下载第 5-10 周所需的 Choreo 库文件到 week05/choreo_lib/
	mkdir -p week05/choreo_lib/spells
	curl -fsSL -o week05/choreo_lib/choreo.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/choreo.qnt
	curl -fsSL -o week05/choreo_lib/template.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/template.qnt
	curl -fsSL -o week05/choreo_lib/spells/basicSpells.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/spells/basicSpells.qnt
	curl -fsSL -o week05/choreo_lib/spells/rareSpells.qnt https://raw.githubusercontent.com/informalsystems/choreo/main/spells/rareSpells.qnt
	@echo "Choreo 库文件已下载至 week05/choreo_lib/"
