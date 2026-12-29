# -*- coding: utf-8 -*-
"""玩具出租管理系统 —— 前台（Flask）"""
from flask import Flask, request, redirect, url_for, render_template
import pymysql
from pymysql.cursors import DictCursor
from config import DB_CONFIG

app = Flask(__name__)


# ---------- 数据库访问 ----------
def get_conn():
    return pymysql.connect(**DB_CONFIG, cursorclass=DictCursor, autocommit=False)


def query(sql, args=None):
    conn = get_conn()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, args)
            return cur.fetchall()
    finally:
        conn.close()


def execute(sql, args=None):
    conn = get_conn()
    try:
        with conn.cursor() as cur:
            n = cur.execute(sql, args)
        conn.commit()
        return n
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def call_proc(sql, args):
    """调用存储过程，返回过程里 SELECT 出来的提示信息"""
    conn = get_conn()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, args)
            row = cur.fetchone()
        conn.commit()
        return (row or {}).get("msg", "执行完成")
    except Exception as e:
        conn.rollback()
        return "失败：" + str(e)
    finally:
        conn.close()


# ---------- 首页 ----------
@app.route("/")
def index():
    stats = query("""SELECT
        (SELECT COUNT(*) FROM toy)                          AS toys,
        (SELECT COUNT(*) FROM toy WHERE status = '在库')     AS in_stock,
        (SELECT COUNT(*) FROM rental WHERE return_date IS NULL) AS renting,
        (SELECT COUNT(*) FROM member)                       AS members""")[0]
    recent = query("SELECT * FROM v_current_rental ORDER BY rent_date DESC")
    return render_template("index.html", stats=stats, recent=recent,
                           msg=request.args.get("msg"))


# ---------- 玩具：进货录入与查询 ----------
@app.route("/toys")
def toys():
    status = request.args.get("status", "")
    if status:
        rows = query("SELECT * FROM toy WHERE status = %s ORDER BY toy_id", (status,))
    else:
        rows = query("SELECT * FROM toy ORDER BY toy_id")
    return render_template("toys.html", toys=rows, status=status,
                           msg=request.args.get("msg"))


@app.route("/toys/add", methods=["POST"])
def toy_add():
    f = request.form
    execute("""INSERT INTO toy(purchase_date, price, attachment_count,
                              damage_status, is_scrapped, status)
               VALUES (%s, %s, %s, %s, 0, '在库')""",
            (f["purchase_date"], f["price"], f["attachment_count"],
             f["damage_status"] or "完好"))
    return redirect(url_for("toys", msg="玩具进货录入成功"))


# ---------- 会员：入会与查询 ----------
@app.route("/members")
def members():
    rows = query("SELECT * FROM member ORDER BY member_id")
    return render_template("members.html", members=rows,
                           msg=request.args.get("msg"))


@app.route("/members/add", methods=["POST"])
def member_add():
    f = request.form
    execute("""INSERT INTO member(name, address, phone, points, deposit)
               VALUES (%s, %s, %s, %s, %s)""",
            (f["name"], f["address"], f["phone"], 10, f["deposit"] or 0))
    return redirect(url_for("members", msg="会员入会成功，赠送 10 点"))


# ---------- 出租 ----------
@app.route("/rent")
def rent():
    members_ = query("SELECT member_id, name, points FROM member ORDER BY member_id")
    toys_ = query("""SELECT toy_id, price, attachment_count
                       FROM toy WHERE status = '在库' AND is_scrapped = 0
                      ORDER BY toy_id""")
    emps = query("SELECT emp_id, name FROM employee ORDER BY emp_id")
    recent = query("SELECT * FROM v_current_rental ORDER BY rent_date DESC")
    return render_template("rent.html", members=members_, toys=toys_,
                           emps=emps, recent=recent, msg=request.args.get("msg"))


@app.route("/rent/do", methods=["POST"])
def rent_do():
    f = request.form
    msg = call_proc("CALL sp_rent_toy(%s, %s, %s)",
                    (f["member_id"], f["toy_id"], f["emp_id"]))
    return redirect(url_for("rent", msg=msg))


# ---------- 归还 ----------
@app.route("/return")
def return_toy():
    rows = query("SELECT * FROM v_current_rental ORDER BY rent_date")
    return render_template("return.html", rows=rows,
                           msg=request.args.get("msg"))


@app.route("/return/do", methods=["POST"])
def return_do():
    f = request.form
    msg = call_proc("CALL sp_return_toy(%s, %s)",
                    (f["rental_id"], f["damage_fee"] or 0))
    return redirect(url_for("return_toy", msg=msg))


# ---------- 玩具盘点 ----------
@app.route("/check")
def check():
    toys_ = query("SELECT toy_id, damage_status, status FROM toy ORDER BY toy_id")
    emps = query("SELECT emp_id, name FROM employee ORDER BY emp_id")
    rows = query("""SELECT c.check_id, c.check_date, c.toy_id,
                           e.name AS emp_name, c.result, c.note
                      FROM inventory_check c
                      JOIN employee e ON c.emp_id = e.emp_id
                     ORDER BY c.check_id DESC LIMIT 10""")
    return render_template("check.html", toys=toys_, emps=emps,
                           rows=rows, msg=request.args.get("msg"))


@app.route("/check/do", methods=["POST"])
def check_do():
    f = request.form
    execute("""INSERT INTO inventory_check(toy_id, emp_id, result, note)
               VALUES (%s, %s, %s, %s)""",
            (f["toy_id"], f["emp_id"], f["result"], f["note"]))
    if f["result"] == "损坏":
        execute("UPDATE toy SET damage_status = %s, status = '维修' WHERE toy_id = %s",
                (f["note"] or "损坏待修", f["toy_id"]))
    elif f["result"] == "报废":
        execute("UPDATE toy SET is_scrapped = 1, status = '报废' WHERE toy_id = %s",
                (f["toy_id"],))
    return redirect(url_for("check", msg="盘点结果已保存"))


# ---------- 交接班结转清 ----------
@app.route("/shift")
def shift():
    emps = query("SELECT emp_id, name FROM employee ORDER BY emp_id")
    rows = query("""SELECT s.shift_id, e.name AS emp_name, s.start_time, s.end_time,
                           s.rental_count, s.return_count, s.damage_fee_total
                      FROM shift s
                      JOIN employee e ON s.emp_id = e.emp_id
                     ORDER BY s.shift_id DESC""")
    return render_template("shift.html", emps=emps, rows=rows,
                           msg=request.args.get("msg"))


@app.route("/shift/do", methods=["POST"])
def shift_do():
    f = request.form
    emp, st, et = f["emp_id"], f["start_time"], f["end_time"]
    execute("""INSERT INTO shift(emp_id, start_time, end_time,
                                 rental_count, return_count, damage_fee_total)
               SELECT %s, %s, %s,
                      (SELECT COUNT(*) FROM rental
                        WHERE emp_id = %s AND rent_date BETWEEN %s AND %s),
                      (SELECT COUNT(*) FROM rental
                        WHERE emp_id = %s AND return_date BETWEEN %s AND %s),
                      (SELECT IFNULL(SUM(damage_fee), 0) FROM rental
                        WHERE emp_id = %s AND return_date BETWEEN %s AND %s)""",
            (emp, st, et, emp, st, et, emp, st, et, emp, st, et))
    return redirect(url_for("shift", msg="交接班已结转清"))


if __name__ == "__main__":
    # 运行后自动打开浏览器，直接看到网页
    import threading
    import webbrowser
    threading.Timer(1.2, lambda: webbrowser.open("http://127.0.0.1:5000")).start()
    app.run(host="127.0.0.1", port=5000, debug=False)