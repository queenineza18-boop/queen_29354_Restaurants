# =====================================================================
# File        : innovation/app.py
# Student     : Queen Ineza            Student ID : 29354
# Group       : C
# Project     : Restaurant Order and Sales Tracking System (ROSTS)
# PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
# Phase       : VII - Innovation
# Purpose     : A small Streamlit app on the live Oracle PDB with three
#               pages: a sales dashboard, a cashier screen that records an
#               order by CALLING the PL/SQL procedures (business rules stay
#               in the database), and a security monitor on the Phase VI
#               DML attempt log. No password is stored in this file: the
#               connection comes from environment variables.
# Run         : see innovation/README.md
# =====================================================================
import os

import oracledb
import pandas as pd
import streamlit as st

st.set_page_config(page_title="ROSTS - Restaurant Orders", layout="wide")


# ---------------------------------------------------------------------
# Connection (thin mode: no Oracle client install needed)
# ---------------------------------------------------------------------
@st.cache_resource
def get_pool():
    user = os.environ.get("ROSTS_DB_USER", "queen_admin")
    password = os.environ.get("ROSTS_DB_PASSWORD")
    dsn = os.environ.get("ROSTS_DB_DSN", "localhost:1521/c_29354_queen_restaurant_db")
    if not password:
        st.error("Set the ROSTS_DB_PASSWORD environment variable before starting the app.")
        st.stop()
    return oracledb.create_pool(user=user, password=password, dsn=dsn, min=1, max=4)


def query(sql, params=None):
    """Read-only query with bind variables (never string concatenation)."""
    with get_pool().acquire() as conn:
        return pd.read_sql(sql, conn, params=params or {})


def ora_message(exc):
    """Turn an Oracle error into the message the PL/SQL raised."""
    err = exc.args[0]
    text = getattr(err, "message", str(err))
    return text.split("\n")[0]


# ---------------------------------------------------------------------
# Page 1 - Sales dashboard
# ---------------------------------------------------------------------
def page_dashboard():
    st.header("Sales dashboard")
    st.caption("Live from ORDERS, ORDER_LINE and the vw_ views in the PDB.")

    k = query("""
        SELECT COUNT(*) AS receipts,
               NVL(SUM(total_amount),0) AS takings,
               ROUND(NVL(AVG(NULLIF(total_amount,0)),0)) AS avg_bill,
               SUM(CASE WHEN loyalty_used = 'Y' THEN 1 ELSE 0 END) AS loyalty
          FROM orders WHERE status <> 'CANCELLED'""").iloc[0]
    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Receipts", f"{int(k.RECEIPTS):,}")
    c2.metric("Takings (IDR)", f"{k.TAKINGS / 1e6:,.2f} M", help=f"{int(k.TAKINGS):,} IDR")
    c3.metric("Average paid bill", f"{int(k.AVG_BILL):,}")
    c4.metric("Loyalty receipts", f"{int(k.LOYALTY):,}")

    daily = query("""SELECT TO_CHAR(sale_day,'YYYY-MM-DD') AS day, receipts, total_amount
                       FROM vw_daily_sales ORDER BY sale_day""")
    left, right = st.columns(2)
    with left:
        st.subheader("Takings per day")
        st.bar_chart(daily.set_index("DAY")["TOTAL_AMOUNT"])
    with right:
        st.subheader("Receipts per hour of day")
        hourly = query("""SELECT TO_NUMBER(TO_CHAR(ordered_at,'HH24')) AS hour, COUNT(*) AS receipts
                            FROM orders GROUP BY TO_CHAR(ordered_at,'HH24') ORDER BY 1""")
        st.bar_chart(hourly.set_index("HOUR")["RECEIPTS"])

    st.subheader("Top 10 products")
    n = st.slider("Show top", 5, 20, 10)
    top = query("""
        SELECT item_name || NVL2(variant, ' (' || variant || ')', '') AS product,
               category_name AS category, units_sold, revenue,
               RANK() OVER (ORDER BY units_sold DESC) AS rank_by_units
          FROM vw_menu_sales
         ORDER BY units_sold DESC
         FETCH FIRST :n ROWS ONLY""", {"n": n})
    st.dataframe(top, hide_index=True, use_container_width=True)

    st.subheader("Low stock")
    low = query("SELECT ingredient_name, unit, qty_on_hand, reorder_level, shortfall FROM vw_low_stock")
    if low.empty:
        st.success("No ingredient is at or below its reorder level.")
    else:
        st.dataframe(low, hide_index=True, use_container_width=True)


# ---------------------------------------------------------------------
# Page 2 - Cashier: record an order through the PL/SQL procedures
# ---------------------------------------------------------------------
def page_cashier():
    st.header("Cashier - new order")
    st.caption("The app only calls PR_CREATE_ORDER, PKG_RESTAURANT_ORDERS.ADD_ORDER_ITEM and "
               "PKG_RESTAURANT_ORDERS.RECORD_PAYMENT. Prices, totals, payment checks and the "
               "Phase VI weekday/holiday rule are all enforced inside Oracle.")

    menu = query("""SELECT menu_item_id,
                           item_name || NVL2(variant, ' (' || variant || ')', '') AS label,
                           unit_price
                      FROM menu_item WHERE is_active = 'Y' AND unit_price > 0
                     ORDER BY item_name, variant""")
    methods = query("SELECT method_code, method_name FROM payment_method ORDER BY method_code")

    labels = {r.LABEL: (int(r.MENU_ITEM_ID), float(r.UNIT_PRICE)) for r in menu.itertuples()}
    chosen = st.multiselect("Items", list(labels.keys()))
    qty = {}
    for item in chosen:
        qty[item] = st.number_input(f"Quantity - {item}", min_value=1, max_value=20, value=1, key=item)
    if chosen:
        preview = sum(labels[i][1] * qty[i] for i in chosen)
        st.write(f"Expected total (tax-inclusive): **{preview:,.0f} IDR**")
    method = st.selectbox("Payment method", methods.METHOD_CODE.tolist())
    loyalty = st.checkbox("Loyalty card presented")

    if st.button("Place order and pay", type="primary", disabled=not chosen):
        with get_pool().acquire() as conn:
            cur = conn.cursor()
            try:
                cur.execute("SAVEPOINT before_app_order")
                ids = cur.execute("""SELECT (SELECT NVL(MAX(order_id),0)+1 FROM orders),
                                            (SELECT NVL(MAX(order_line_id),0) FROM order_line),
                                            (SELECT NVL(MAX(payment_id),0)+1 FROM payment)
                                       FROM dual""").fetchone()
                order_id, line_base, payment_id = int(ids[0]), int(ids[1]), int(ids[2])
                order_no = f"APP-{order_id}"
                result = cur.var(str)
                cur.callproc("PR_CREATE_ORDER",
                             [order_id, order_no, "SHOP001", None, "OPEN",
                              "Y" if loyalty else "N", result])
                for n, item in enumerate(chosen, start=1):
                    cur.callproc("PKG_RESTAURANT_ORDERS.ADD_ORDER_ITEM",
                                 [line_base + n, order_id, labels[item][0], n, qty[item], result])
                balance = cur.callfunc("PKG_RESTAURANT_ORDERS.GET_ORDER_BALANCE",
                                       oracledb.DB_TYPE_NUMBER, [order_id])
                cur.callproc("PKG_RESTAURANT_ORDERS.RECORD_PAYMENT",
                             [payment_id, order_id, method, balance, result])
                conn.commit()
                st.success(f"Order {order_no} saved and paid: {balance:,.0f} IDR. {result.getvalue()}")
            except oracledb.DatabaseError as exc:
                conn.rollback()
                st.error(f"Oracle refused the order: {ora_message(exc)}")
                st.info("Nothing was saved (the whole order was rolled back). "
                        "The attempt is still recorded in the security log.")

    st.subheader("Latest orders")
    st.dataframe(query("""SELECT order_no, TO_CHAR(ordered_at,'YYYY-MM-DD HH24:MI') AS ordered_at,
                                 status, total_amount, amount_paid, loyalty_used
                            FROM orders ORDER BY ordered_at DESC FETCH FIRST 10 ROWS ONLY"""),
                 hide_index=True, use_container_width=True)


# ---------------------------------------------------------------------
# Page 3 - Security monitor on the Phase VI attempt log
# ---------------------------------------------------------------------
def page_security():
    st.header("Security monitor")
    st.caption("Every INSERT, UPDATE or DELETE attempt on a protected table, from DML_ATTEMPT_LOG.")

    s = query("""SELECT SUM(CASE WHEN result='DENIED'  THEN 1 ELSE 0 END) AS denied,
                        SUM(CASE WHEN result='ALLOWED' THEN 1 ELSE 0 END) AS allowed,
                        SUM(CASE WHEN result='BYPASSED' THEN 1 ELSE 0 END) AS bypassed
                   FROM dml_attempt_log""").iloc[0]
    c1, c2, c3 = st.columns(3)
    c1.metric("Denied attempts", int(s.DENIED or 0))
    c2.metric("Allowed attempts", int(s.ALLOWED or 0))
    c3.metric("Loader bypass", int(s.BYPASSED or 0))

    st.subheader("Denied attempts per user per day")
    per_day = query("""SELECT TO_CHAR(TRUNC(attempted_at),'YYYY-MM-DD') AS day, db_user, COUNT(*) AS denied
                         FROM dml_attempt_log WHERE result = 'DENIED'
                        GROUP BY TRUNC(attempted_at), db_user ORDER BY 1, 2""")
    if not per_day.empty:
        st.bar_chart(per_day.pivot_table(index="DAY", columns="DB_USER", values="DENIED", fill_value=0))

    st.subheader("Latest attempts")
    result = st.radio("Result", ["ALL", "DENIED", "ALLOWED", "BYPASSED"], horizontal=True)
    st.dataframe(query("""SELECT TO_CHAR(attempted_at,'YYYY-MM-DD HH24:MI:SS') AS at, db_user,
                                 table_name, operation, result, message
                            FROM dml_attempt_log
                           WHERE :r = 'ALL' OR result = :r
                           ORDER BY attempted_at DESC FETCH FIRST 25 ROWS ONLY""", {"r": result}),
                 hide_index=True, use_container_width=True)

    st.subheader("Holidays of the upcoming month")
    st.dataframe(query("""SELECT TO_CHAR(holiday_date,'YYYY-MM-DD DY') AS holiday_date, holiday_name
                            FROM holidays
                           WHERE holiday_date >= ADD_MONTHS(TRUNC(SYSDATE,'MM'),1)
                             AND holiday_date <  ADD_MONTHS(TRUNC(SYSDATE,'MM'),2)
                           ORDER BY holiday_date"""),
                 hide_index=True, use_container_width=True)


# ---------------------------------------------------------------------
st.sidebar.title("ROSTS")
st.sidebar.caption("Queen Ineza - 29354 - Group C\nPDB C_29354_QUEEN_RESTAURANT_DB")
PAGES = ["Sales dashboard", "Cashier - new order", "Security monitor"]
start = {"dashboard": 0, "cashier": 1, "security": 2}.get(st.query_params.get("page", ""), 0)
page = st.sidebar.radio("Page", PAGES, index=start)
{"Sales dashboard": page_dashboard,
 "Cashier - new order": page_cashier,
 "Security monitor": page_security}[page]()
