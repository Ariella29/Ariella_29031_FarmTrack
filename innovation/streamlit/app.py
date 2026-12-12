# Student: IRIZA NTAGANDA Ariella
# Student ID: 29031
# Group: B
# Project: FarmTrack - Farming System Database
# Innovation: Smart Harvest Preservation

import os
from datetime import date
import streamlit as st
import oracledb
import pandas as pd

st.set_page_config(
    page_title="FarmTrack",
    page_icon="🌱",
    layout="wide"
)

st.title("FarmTrack")
st.subheader("Smart Harvest Preservation and Waste Prevention")

st.caption(
    "IRIZA NTAGANDA Ariella | 29031 | Group B"
)

def connect():
    return oracledb.connect(
        user="FT_APEX_APP",
        password=os.environ["FARMTRACK_PASSWORD"],
        dsn="localhost:1521/B_29031_ARIELLA_FARMTRACK_DB"
    )

try:
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT HarvestID, CropName, HarvestDate,
                       QuantityKg, StorageMethod,
                       EstimatedExpiryDate, DaysRemaining,
                       HarvestStatus
                FROM ARIELLA_ADMIN.vw_harvest_monitor
                ORDER BY DaysRemaining
            """)

            df = pd.DataFrame(
                cur.fetchall(),
                columns=[
                    "ID", "Crop", "Harvest Date",
                    "Quantity (kg)", "Storage",
                    "Estimated Expiry", "Days Remaining",
                    "Status"
                ]
            )

            cur.execute("""
                SELECT CropCode, CropName
                FROM ARIELLA_ADMIN.crop
                WHERE UPPER(TRIM(CropName)) IN (
                    'MAIZE', 'CASSAVA', 'SWEET POTATO',
                    'BUSH BEAN', 'TOMATO', 'COOKING BANANA'
                )
                ORDER BY CropName
            """)

            crops = {
                name: code for code, name in cur.fetchall()
            }

except (oracledb.Error, KeyError) as error:
    st.error(str(error))
    st.stop()

st.success("Connected to Oracle FarmTrack database")

st.caption("PDB: B_29031_ARIELLA_FARMTRACK_DB")

a, b, c, d = st.columns(4)

a.metric("Total Harvests", len(df))
b.metric("Total Quantity (kg)", float(df["Quantity (kg)"].sum()))
c.metric("At Risk", int(df["Status"].isin(
    ["WARNING", "CRITICAL", "EXPIRED"]
).sum()))
d.metric("Expired", int((df["Status"] == "EXPIRED").sum()))

st.header("Harvest Monitor")

st.dataframe(
    df,
    hide_index=True,
    use_container_width=True
)

st.header("Preservation Status")

st.bar_chart(df["Status"].value_counts())

st.info(
    "Shelf-life estimates are demonstration assumptions, "
    "not certified food safety recommendations."
)

st.divider()

st.header("Register Harvest")

with st.form("register_harvest"):
    crop = st.selectbox("Crop", list(crops))
    harvest_date = st.date_input(
        "Harvest Date", value=date.today(),
        max_value=date.today()
    )
    quantity = st.number_input(
        "Quantity (kg)", min_value=0.01,
        value=10.0
    )
    storage = st.selectbox(
        "Storage Method",
        ["AMBIENT", "REFRIGERATED", "DRIED"]
    )

    submitted = st.form_submit_button("Register Harvest")

if submitted:
    try:
        with connect() as conn:
            with conn.cursor() as cur:
                harvest_id = cur.var(oracledb.NUMBER)

                cur.callproc(
                    "ARIELLA_ADMIN.pr_register_harvest",
                    [
                        crops[crop],
                        harvest_date,
                        quantity,
                        storage,
                        harvest_id
                    ]
                )

                conn.commit()
                st.success(
                    f"Harvest registered. ID: {harvest_id.getvalue()}"
                )

    except oracledb.Error as error:
        st.error(str(error))

st.divider()

st.header("Preservation Alerts")

if st.button("Generate Alerts"):
    try:
        with connect() as conn:
            with conn.cursor() as cur:
                count = cur.var(oracledb.NUMBER)

                cur.callproc(
                    "ARIELLA_ADMIN.pr_generate_harvest_alerts",
                    [count]
                )

                conn.commit()

                st.success(
                    f"New alerts generated: {count.getvalue()}"
                )

    except oracledb.Error as error:
        st.error(str(error))

if st.button("Refresh Dashboard"):
    st.rerun()

st.caption(
    "Security: restricted database account, "
    "PL/SQL procedures and Oracle security triggers."
)
