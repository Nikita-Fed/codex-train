# Занятие 5. Subagents and Multi-agent Workflow

**Статус** — завершено.

## Цель

Проверить делегирование, передачу контекста и жизненный цикл Subagents в Codex для IntelliJ IDEA. Сравнить наблюдения по времени и качеству Code Review и проверить способы организации параллельной работы с файлами.

## Subagent Delegation и Lifecycle

IntelliJ IDEA в учебном окружении поддерживает создание реальных Subagents. Три исследовательских агента успешно работали параллельно.

Проверили `spawn_agent`, `wait_agent`, `followup_task` и `list_agents`. Follow-up сохранил контекст Subagent. Наблюдали переход `running → completed → running → completed`. Interrupt экспериментально не проверяли.

## Context Isolation

| Эксперимент | Наблюдение |
| --- | --- |
| `fork_turns: none` | Subagent не получил ни одного из пяти экспериментальных фактов из истории Parent Agent. |
| `fork_turns: all` | Subagent восстановил все пять фактов. |
| Explicit Context Passing | Первая попытка явно передать два значения не удалась. Точная причина неизвестна. Повторные эксперименты со структурированными входными данными подтвердили передачу контекста. |

## Performance

| Режим | Время, с | Контекст измеряемого агента, токены |
| --- | ---: | ---: |
| Single Agent | 73 | 36 622 |
| Sequential Subagents | 238 | 32 366 |
| Parallel Subagents | 94 | 29 410 |

Для Sequential Subagents и Parallel Subagents измеряли контекст Parent Agent. Общий расход токенов всех агентов неизвестен. Для каждого режима приведён один замер, поэтому этих данных недостаточно для полноценного benchmark.

## Custom Agents

Создали конфигурацию [`java_reviewer.toml`](../.codex/agents/java_reviewer.toml) и подтвердили выбор роли через `agent_type`. Применение `developer_instructions` проверили диагностическим маркером и удалили его из финальной конфигурации. Custom Agent самостоятельно применил [Skill `java-code-review`](../.agents/skills/java-code-review/SKILL.md).

## Code Review

| Эксперимент | Найдено дефектов | Ложные замечания | Severity Accuracy |
| --- | ---: | ---: | ---: |
| 1 | 10 из 10 | 0 | 90% |
| 2 | 10 из 10 | 0 | 90% |
| 3 | 10 из 10 | 0 | 80% |
| 4 | 10 из 10 | 0 | 80% |

После улучшения Skill ошибки подсчёта замечаний не повторились. Полное время измерили только для части запусков. В последнем отчёте отсутствовали точные номера строк. Эти результаты не доказывают превосходство одного подхода по качеству ревью.

## Windows Environment

| Наблюдение | Результат |
| --- | --- |
| PowerShell Execution Policy | Политика пользователя `CodexSandboxOffline` блокировала запуск PowerShell-скрипта. |
| Git Bash | Подтвердили вызов через абсолютный путь к `bash.exe`. Создали [Bash-скрипт](../.agents/skills/java-code-review/scripts/get-git-review-context.sh), сохранили [PowerShell-версию](../.agents/skills/java-code-review/scripts/Get-GitReviewContext.ps1) и закрепили LF для Bash-скрипта через [`.gitattributes`](../.agents/skills/java-code-review/scripts/.gitattributes). |
| Проверки Bash-скрипта | Пройдены 28 из 28 сценариев. Linux и macOS экспериментально не проверяли. |
| Реальный Code Review | Bash-скрипт завершился с кодом `0` за 0,498 секунды без fallback. |
| Maven | Перенесли в Program Files и добавили в System PATH. `mvn verify` успешно выполнился с разовым разрешением. Проблемы offline-сборки и предупреждения `Access is denied` остаются открытыми. |

## Shared Workspace, Lost Update и File Ownership

| Эксперимент | Что наблюдали |
| --- | --- |
| Shared Workspace | Writer создал файл, Reader и Parent Agent прочитали его. Все агенты использовали одну рабочую директорию. Context Isolation сам по себе не даёт Workspace Isolation. |
| Lost Update | Оба агента прочитали `0` и независимо вычислили `1`. После двух записей получили `1` вместо `2`. Конфликт намеренно воспроизвели в контролируемых условиях. |
| File Ownership | Два агента одновременно находились в состоянии `running`. Каждый записал `1` в свой файл. Parent Agent интегрировал результат `2`. За принадлежность файлов отвечали инструкции, технической блокировки не было. |

## Git Worktrees и Semantic Merge

Временный репозиторий использовали для эксперимента с двумя worktrees. Main Workspace сохранил `0`, Worktree A получил `1`, Worktree B получил `10`. Незакоммиченные изменения каждого worktree оставались в его рабочей директории.

При интеграции воспроизвели Merge Conflict. Значения составили `Base = 0`, `Ours = 1` и `Theirs = 10`. Semantic Merge сохранил обе операции, итоговое значение составило `11`. Оба экспериментальных коммита вошли в историю `main` временного репозитория.

Для ошибок dubious ownership использовали точечные параметры `git -c safe.directory`. Защищённые Git-операции выполняли с разовыми разрешениями. Глобальные настройки безопасности в эксперименте не меняли.
