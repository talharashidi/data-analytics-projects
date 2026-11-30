"""Rebuild descriptive hospital-utilization portfolio figures from local source CSVs.

Raw source files are not distributed. See data/raw/README.md for expected paths.
"""
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
OUT = ROOT / "outputs" / "figures"
OUT.mkdir(parents=True, exist_ok=True)
MONTHS = ["Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
AGE = ["Age 0 to 4", "Age 5 to 19", "Age 20 to 64", "Age 65 to 84", "Age 85+"]


def load(rel: str) -> pd.DataFrame:
    p = RAW / rel
    if not p.exists():
        raise FileNotFoundError(f"Missing source data: {p}\nSee data/raw/README.md for required files.")
    return pd.read_csv(p, encoding="utf-8-sig")


def save(fig, name: str) -> None:
    fig.tight_layout()
    fig.savefig(OUT / name, dpi=240, bbox_inches="tight")
    plt.close(fig)


def age_sex_monthly() -> None:
    fig, axes = plt.subplots(1, 2, figsize=(12, 5), sharey=False)
    monthly_totals = {}
    for sex, ax in zip(["female", "male"], axes):
        pre = load(f"Inpatient age and sex/{sex}_2019.csv")
        pan = load(f"Inpatient age and sex/{sex}_2020.csv")
        pre["Date"] = pd.to_datetime(pre["Date"])
        pan["Date"] = pd.to_datetime(pan["Date"])
        pre = pre[pre.Date.dt.month.between(3, 12)].sort_values("Date")
        pan = pan[pan.Date.dt.month.between(3, 12)].sort_values("Date")
        pre_total = pre[AGE].sum(axis=1)
        pan_total = pan[AGE].sum(axis=1)
        monthly_totals[sex] = (pre_total.to_numpy(), pan_total.to_numpy())
        ax.plot(MONTHS, pre_total, marker="o", label="2019 (matched months)")
        ax.plot(MONTHS, pan_total, marker="s", label="2020")
        ax.set_title(sex.capitalize())
        ax.set_xlabel("Month")
        ax.set_ylabel("Admissions (source counts)")
        ax.tick_params(axis="x", rotation=35)
        ax.grid(axis="y", alpha=.25)
        ax.legend(frameon=False)
    fig.suptitle("Monthly Inpatient Admissions by Sex — March to December")
    save(fig, "monthly_admissions_by_sex_matched.png")



def age_group_change() -> None:
    changes = {}
    for sex in ["female", "male"]:
        pre = load(f"Inpatient age and sex/{sex}_2019.csv")
        pan = load(f"Inpatient age and sex/{sex}_2020.csv")
        pre["Date"] = pd.to_datetime(pre["Date"])
        pan["Date"] = pd.to_datetime(pan.Date)
        pre = pre[pre.Date.dt.month.between(3,12)]
        pan = pan[pan.Date.dt.month.between(3,12)]
        changes[sex] = [(pan[c].sum()/pre[c].sum()-1)*100 for c in AGE]
    fig, ax = plt.subplots(figsize=(10,5.5))
    x = range(len(AGE)); width=.36
    ax.bar([i-width/2 for i in x], changes["female"], width, label="Female")
    ax.bar([i+width/2 for i in x], changes["male"], width, label="Male")
    ax.axhline(0, linewidth=1)
    ax.set_xticks(list(x)); ax.set_xticklabels(AGE, rotation=20, ha="right")
    ax.set_ylabel("Change in admission counts (%)")
    ax.set_title("March–December Admission Count Change by Age Group and Sex")
    ax.legend(frameon=False); ax.grid(axis="y", alpha=.25)
    save(fig, "admissions_change_by_age_sex.png")


def los_matched() -> None:
    df = load("patient_flow/LOS_pre_pan.csv")
    pre = df.iloc[:6, 3:13].apply(pd.to_numeric, errors="coerce")
    pan = df.iloc[8:14, 3:13].apply(pd.to_numeric, errors="coerce")
    names = df.iloc[:6, 0].astype(str).str.strip().tolist()
    avg_pre = pre.mean(axis=1).to_numpy(); avg_pan = pan.mean(axis=1).to_numpy()
    fig, ax = plt.subplots(figsize=(10,6))
    y = range(len(names)); height=.36
    ax.barh([i-height/2 for i in y], avg_pre, height, label="Mar–Dec 2019")
    ax.barh([i+height/2 for i in y], avg_pan, height, label="Mar–Dec 2020")
    ax.set_yticks(list(y)); ax.set_yticklabels(names)
    ax.invert_yaxis()
    ax.set_xlabel("Mean monthly average LOS (days)")
    ax.set_title("Average Length of Stay by Discharge Destination — Matched Months")
    ax.legend(frameon=False); ax.grid(axis="x", alpha=.25)
    save(fig, "los_matched_periods.png")


def income_share() -> None:
    df = load("Income_geog/By_demog.csv")
    pre = df.iloc[4:9, 1:13].apply(pd.to_numeric, errors="coerce")
    pan = df.iloc[4:9, 14:26].apply(pd.to_numeric, errors="coerce")
    quintiles = ["Q1 (lowest)", "Q2", "Q3", "Q4", "Q5 (highest)"]
    # Compare shares aggregated over each 12-month, month-aligned period.
    p_share = pre.sum(axis=1) / pre.to_numpy().sum() * 100
    c_share = pan.sum(axis=1) / pan.to_numpy().sum() * 100
    fig, ax = plt.subplots(figsize=(8.5,5.2))
    x=range(5); w=.36
    ax.bar([i-w/2 for i in x], p_share, w, label="2019")
    ax.bar([i+w/2 for i in x], c_share, w, label="Mar 2020–Feb 2021 (month-aligned)")
    ax.set_xticks(list(x)); ax.set_xticklabels(quintiles, rotation=12, ha="right")
    ax.set_ylabel("Share of admissions represented in quintile (%)")
    ax.set_title("Income Quintile Distribution — Month-Aligned Periods")
    ax.legend(frameon=False); ax.grid(axis="y", alpha=.25)
    save(fig, "income_quintile_period_share.png")


def urban_rural_matched() -> None:
    df=load("Income_geog/By_demog.csv")
    pre=df.iloc[:2,3:13].apply(pd.to_numeric,errors="coerce")
    pan=df.iloc[:2,16:26].apply(pd.to_numeric,errors="coerce")
    labels=["Urban","Rural"]
    fig,axes=plt.subplots(1,2,figsize=(12,4.8))
    for i,(label,ax) in enumerate(zip(labels,axes)):
        ax.plot(MONTHS,pre.iloc[i].values,marker="o",label="2019")
        ax.plot(MONTHS,pan.iloc[i].values,marker="s",label="2020")
        ax.set_title(label); ax.set_ylabel("Admission counts (source values)")
        ax.tick_params(axis="x",rotation=35); ax.grid(axis="y",alpha=.25)
        if i==0: ax.legend(frameon=False)
    fig.suptitle("Monthly Admissions by Urban/Rural Status — Matched Months")
    save(fig,"urban_rural_matched_months.png")


def period_summary_bars() -> None:
    adm=load("patient_flow/admit_from.csv")
    fig,ax=plt.subplots(figsize=(8.5,5.2))
    adm=adm.set_index("Admitted from")
    adm[["prepandemic","pandemic"]] = adm[["prepandemic","pandemic"]].apply(pd.to_numeric, errors="coerce")
    adm[["prepandemic","pandemic"]].plot(kind="barh",ax=ax)
    ax.set_xlabel("Reported summary values (interpretation pending source-definition check)")
    ax.set_title("Admission Source — Period Summary Comparison")
    ax.grid(axis="x",alpha=.25); ax.legend(frameon=False)
    save(fig,"admission_source_period_summary.png")

    df=load("patient_flow/Discharge_to.csv").iloc[:6,:3].copy()
    df.columns=["Discharge destination","Pre-pandemic","Pandemic"]
    df[["Pre-pandemic","Pandemic"]] = df[["Pre-pandemic","Pandemic"]].apply(pd.to_numeric, errors="coerce")
    df=df.set_index("Discharge destination")
    fig,ax=plt.subplots(figsize=(9,5.5))
    df.plot(kind="barh",ax=ax)
    ax.set_xlabel("Reported period summary values (unit requires source confirmation)")
    ax.set_title("Discharge Destination — Period Summary Comparison")
    ax.grid(axis="x",alpha=.25); ax.legend(frameon=False)
    save(fig,"discharge_destination_period_summary.png")


def main() -> None:
    age_sex_monthly(); age_group_change(); los_matched(); income_share(); urban_rural_matched(); period_summary_bars()
    print(f"Figures written to {OUT}")

if __name__ == "__main__":
    main()
