(function () {
    "use strict";

    function initIcons() {
        if (window.lucide) {
            window.lucide.createIcons({
                attrs: {
                    "aria-hidden": "true"
                }
            });
        }
    }

    function initFlashMessages() {
        document.querySelectorAll(".flash").forEach(function (flash) {
            var close = flash.querySelector(".flash-close");
            if (close) {
                close.addEventListener("click", function () {
                    flash.remove();
                });
            }
            window.setTimeout(function () {
                if (document.body.contains(flash)) {
                    flash.style.opacity = "0";
                    flash.style.transform = "translateY(-5px)";
                    window.setTimeout(function () {
                        flash.remove();
                    }, 220);
                }
            }, 5200);
        });
    }

    function initPasswordToggles() {
        document.querySelectorAll(".password-toggle").forEach(function (button) {
            button.addEventListener("click", function () {
                var input = button.closest(".input-wrap").querySelector("input");
                if (!input) {
                    return;
                }
                var reveal = input.type === "password";
                input.type = reveal ? "text" : "password";
                button.setAttribute("aria-label", reveal ? "隐藏密码" : "显示密码");
                button.innerHTML = reveal
                    ? '<i data-lucide="eye-off"></i>'
                    : '<i data-lucide="eye"></i>';
                initIcons();
            });
        });
    }

    function initDemoAccounts() {
        document.querySelectorAll(".demo-account").forEach(function (button) {
            button.addEventListener("click", function () {
                var usernameInput = document.querySelector('input[name="username"]');
                var passwordInput = document.querySelector('input[name="password"]');
                if (!usernameInput || !passwordInput) {
                    return;
                }
                usernameInput.value = button.dataset.username || "";
                passwordInput.value = button.dataset.password || "";
                passwordInput.focus();
            });
        });
    }

    function initCounselorSelection() {
        var selectedId = document.querySelector("#selectedCounselorId");
        if (!selectedId) {
            return;
        }
        document.querySelectorAll(".counselor-select").forEach(function (button) {
            button.addEventListener("click", function () {
                selectedId.value = button.dataset.counselorId || "";
                var name = document.querySelector("#selectedCounselorName");
                var detail = document.querySelector("#selectedCounselorDetail");
                var initial = document.querySelector("#selectedCounselorInitial");
                if (name) {
                    name.textContent = button.dataset.counselorName || "已选择咨询师";
                }
                if (detail) {
                    detail.textContent = button.dataset.counselorDetail || "";
                }
                if (initial) {
                    initial.textContent = button.dataset.counselorInitial || "心";
                    initial.className = "avatar avatar-sm tone-" + (button.dataset.counselorTone || "sage");
                }
                document.querySelectorAll(".counselor-select").forEach(function (other) {
                    var label = other.querySelector(".button-label");
                    if (label) {
                        label.textContent = other === button ? "已选择" : "选择咨询师";
                    }
                });
                document.dispatchEvent(new CustomEvent("counselor:selected", {
                    detail: { id: selectedId.value }
                }));
                var form = document.querySelector("#bookingForm");
                if (form && window.matchMedia("(max-width: 980px)").matches) {
                    form.scrollIntoView({ behavior: "smooth", block: "start" });
                }
            });
        });
    }

    function initAvailability() {
        var form = document.querySelector("[data-availability-url]");
        if (!form) {
            return;
        }
        var counselorInput = form.querySelector('input[name="counselorId"]');
        var dateInput = form.querySelector('input[name="appointmentDate"]');
        var status = document.querySelector("#availabilityStatus");
        var options = Array.from(form.querySelectorAll(".time-option"));
        if (!counselorInput || !dateInput || !options.length) {
            return;
        }

        options.forEach(function (option) {
            var input = option.querySelector('input[type="radio"]');
            var label = option.querySelector("span");
            if (input && label) {
                label.dataset.availableText = label.textContent.trim();
            }
        });

        function resetOptions(message) {
            options.forEach(function (option) {
                var input = option.querySelector('input[type="radio"]');
                var label = option.querySelector("span");
                option.classList.remove("unavailable");
                if (input) {
                    input.disabled = false;
                    input.required = true;
                }
                if (label) {
                    label.textContent = label.dataset.availableText || "";
                }
            });
            if (status) {
                status.textContent = message;
                status.classList.remove("error");
            }
        }

        async function loadAvailability() {
            var counselorId = counselorInput.value;
            var date = dateInput.value;
            if (!counselorId || !date) {
                resetOptions("选择咨询师和日期后，将显示已被占用的时段。");
                return;
            }
            if (status) {
                status.textContent = "正在查询可预约时段...";
                status.classList.remove("error");
            }
            try {
                var url = new URL(form.getAttribute("data-availability-url"), window.location.origin);
                url.searchParams.set("counselorId", counselorId);
                url.searchParams.set("date", date);
                var response = await fetch(url.toString(), {
                    headers: { "Accept": "application/json" }
                });
                var data = await response.json();
                if (!response.ok) {
                    throw new Error(data.error || "无法获取预约时段");
                }
                var taken = new Set(data.taken || []);
                var availableCount = 0;
                options.forEach(function (option) {
                    var input = option.querySelector('input[type="radio"]');
                    var label = option.querySelector("span");
                    if (!input || !label) {
                        return;
                    }
                    var isTaken = taken.has(input.value);
                    option.classList.toggle("unavailable", isTaken);
                    input.disabled = isTaken;
                    label.textContent = isTaken
                        ? label.dataset.availableText + " 已约"
                        : label.dataset.availableText;
                    if (isTaken && input.checked) {
                        input.checked = false;
                    }
                    if (!isTaken) {
                        availableCount += 1;
                    }
                });
                if (status) {
                    status.textContent = availableCount > 0
                        ? "该日期还有 " + availableCount + " 个时段可预约，已约时段不可选择。"
                        : "该日期已无可预约时段，请选择其他日期。";
                    status.classList.toggle("error", availableCount === 0);
                }
            } catch (error) {
                resetOptions("暂时无法获取时段情况，请稍后重试。");
                if (status) {
                    status.textContent = error.message || "暂时无法获取时段情况，请稍后重试。";
                    status.classList.add("error");
                }
            }
        }

        dateInput.addEventListener("change", loadAvailability);
        document.addEventListener("counselor:selected", loadAvailability);
        loadAvailability();
    }

    function initDateMinimum() {
        document.querySelectorAll('input[type="date"][data-min-tomorrow]').forEach(function (input) {
            var tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            var value = [
                tomorrow.getFullYear(),
                String(tomorrow.getMonth() + 1).padStart(2, "0"),
                String(tomorrow.getDate()).padStart(2, "0")
            ].join("-");
            input.min = value;
            if (!input.value) {
                input.value = value;
            }
        });
    }

    function initCharacterCounters() {
        document.querySelectorAll("[data-character-count]").forEach(function (field) {
            var targetId = field.getAttribute("data-character-count");
            var counter = document.getElementById(targetId);
            if (!counter) {
                return;
            }
            function update() {
                counter.textContent = field.value.length + " / " + (field.maxLength > 0 ? field.maxLength : "");
            }
            field.addEventListener("input", update);
            update();
        });
    }

    function initFilters() {
        document.querySelectorAll("[data-filter-target]").forEach(function (group) {
            var targetSelector = group.getAttribute("data-filter-target");
            var items = document.querySelectorAll(targetSelector);
            var buttons = group.querySelectorAll("[data-filter]");
            var emptySelector = group.getAttribute("data-filter-empty");
            var emptyState = emptySelector ? document.querySelector(emptySelector) : null;

            if (!items.length) {
                group.hidden = true;
                return;
            }

            var counts = {};
            items.forEach(function (item) {
                var status = item.dataset.status || "UNKNOWN";
                counts[status] = (counts[status] || 0) + 1;
                counts.ALL = (counts.ALL || 0) + 1;
            });

            buttons.forEach(function (button) {
                var filter = button.getAttribute("data-filter");
                var count = document.createElement("span");
                count.className = "count";
                count.textContent = counts[filter] || 0;
                button.appendChild(count);
            });

            function applyFilter(button) {
                var filter = button.getAttribute("data-filter");
                var visibleCount = 0;
                buttons.forEach(function (other) {
                    var active = other === button;
                    other.classList.toggle("active", active);
                    other.setAttribute("aria-pressed", active ? "true" : "false");
                });
                items.forEach(function (item) {
                    var visible = filter === "ALL" || item.dataset.status === filter;
                    item.hidden = !visible;
                    if (visible) {
                        visibleCount += 1;
                    }
                });
                if (emptyState) {
                    emptyState.hidden = visibleCount !== 0;
                }
            }

            buttons.forEach(function (button) {
                button.addEventListener("click", function () {
                    applyFilter(button);
                });
            });

            var initialButton = group.querySelector("[data-filter].active") || buttons[0];
            if (initialButton) {
                applyFilter(initialButton);
            }
        });
    }

    function initConfirmActions() {
        document.querySelectorAll("[data-confirm]").forEach(function (element) {
            element.addEventListener("click", function (event) {
                if (!window.confirm(element.getAttribute("data-confirm"))) {
                    event.preventDefault();
                }
            });
        });
    }

    function initMoodLinks() {
        var selectedMood = document.querySelector("input[name='mood'][data-preselected='true']");
        if (selectedMood) {
            selectedMood.checked = true;
        }
    }

    function initRecordSelection() {
        var items = document.querySelectorAll("[data-record-target]");
        if (!items.length) {
            return;
        }
        items.forEach(function (item) {
            item.addEventListener("click", function () {
                var target = document.getElementById(item.getAttribute("data-record-target"));
                if (!target) {
                    return;
                }
                items.forEach(function (other) {
                    other.classList.toggle("active", other === item);
                });
                document.querySelectorAll(".record-detail").forEach(function (panel) {
                    panel.hidden = panel !== target;
                });
            });
        });
    }

    function initDirectoryFilter() {
        var table = document.querySelector("[data-directory-table]");
        if (!table) {
            return;
        }
        var search = document.querySelector("[data-directory-search]");
        var role = document.querySelector("[data-directory-role]");
        var count = document.querySelector("[data-directory-count]");
        var rows = Array.from(table.querySelectorAll("tbody tr")).filter(function (row) {
            return !row.hasAttribute("data-directory-empty");
        });
        var emptyRow = table.querySelector("[data-directory-empty]");

        function apply() {
            var keyword = search ? search.value.trim().toLowerCase() : "";
            var selectedRole = role ? role.value : "ALL";
            var visible = 0;
            rows.forEach(function (row) {
                var matchesKeyword = !keyword || row.innerText.toLowerCase().includes(keyword);
                var matchesRole = selectedRole === "ALL" || row.dataset.role === selectedRole;
                row.hidden = !(matchesKeyword && matchesRole);
                if (!row.hidden) {
                    visible += 1;
                }
            });
            if (emptyRow) {
                emptyRow.hidden = visible !== 0;
            }
            if (count) {
                count.textContent = "显示 " + visible + " 个账号";
            }
        }

        if (search) {
            search.addEventListener("input", apply);
        }
        if (role) {
            role.addEventListener("change", apply);
        }
        apply();
    }

    function initDialogs() {
        document.querySelectorAll("[data-dialog-open]").forEach(function (button) {
            button.addEventListener("click", function () {
                var dialog = document.getElementById(button.getAttribute("data-dialog-open"));
                if (dialog && typeof dialog.showModal === "function") {
                    dialog.showModal();
                }
            });
        });
        document.querySelectorAll("[data-dialog-close]").forEach(function (button) {
            button.addEventListener("click", function () {
                var dialog = button.closest("dialog");
                if (dialog) {
                    dialog.close();
                }
            });
        });
        document.querySelectorAll("dialog.app-dialog").forEach(function (dialog) {
            dialog.addEventListener("click", function (event) {
                if (event.target === dialog) {
                    dialog.close();
                }
            });
        });
    }

    document.addEventListener("DOMContentLoaded", function () {
        initIcons();
        initFlashMessages();
        initPasswordToggles();
        initDemoAccounts();
        initCounselorSelection();
        initAvailability();
        initDateMinimum();
        initCharacterCounters();
        initFilters();
        initConfirmActions();
        initMoodLinks();
        initRecordSelection();
        initDirectoryFilter();
        initDialogs();
    });
})();
