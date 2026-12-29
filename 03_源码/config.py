# -*- coding: utf-8 -*-
"""数据库连接参数：优先读环境变量，本地开发可放在 config_local.py 里（该文件不提交到仓库）"""
import os

DB_CONFIG = {
    "host": os.getenv("TOY_DB_HOST", "127.0.0.1"),
    "port": int(os.getenv("TOY_DB_PORT", "3306")),
    "user": os.getenv("TOY_DB_USER", "root"),
    "password": os.getenv("TOY_DB_PASSWORD", ""),
    "database": os.getenv("TOY_DB_NAME", "toy_rental"),
    "charset": "utf8mb4",
}

# 本地运行时，如果同目录下有 config_local.py，就覆盖默认值。
# config_local.py 已在 .gitignore 中排除，不会被上传。
try:
    from config_local import LOCAL_DB_CONFIG  # noqa: F401

    DB_CONFIG.update(LOCAL_DB_CONFIG)
except Exception:
    pass
