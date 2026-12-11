# VendBridge — App Performance Dashboard

**Industry:** Mobile App / Product Analytics  
**Tools:** Microsoft Excel (data cleaning), Tableau (calculated fields, parameters and interactive dashboards)  
**Skills:** Data cleaning, KPI design, month-over-month analysis, dynamic measure selection and dashboard design.

## Dashboard

**User Acquisition Report (Overview)**

![User Acquisition Report](images/user-acquisition-overview.png)

**User Engagement Report**

![User Engagement Report](images/user-engagement-report.png)

## Business Problem

VendBridge is a fictional mobile app available on Android and iOS across five regions. The team needed a unified view of user acquisition, engagement and app stability to monitor monthly performance and identify issues such as rising crashes or uninstalls.

## Objectives

- Track installs, sign-ups, sign-up rate and uninstalls.
- Monitor daily active users (DAU), transactions and average time spent per user.
- Monitor app crashes.
- Compare each month with the previous month and break results down by region and device.

## Scope & Data

- 920 daily records.
- Period: June–August 2023.
- Regions: US, Canada, EMEA, APAC and LATAM.
- Devices: Android and iOS.
- Measures included installs, sign-ups, DAU, transactions, uninstalls, crashes and average time spent per user.

## Methodology

1. Removed duplicate records and handled blank values in Excel.
2. Created current-month and previous-month calculated fields driven by a month-selection parameter.
3. Built month-over-month percentage changes, separating positive and negative values for distinct visual indicators.
4. Calculated sign-up and churn rates.
5. Added parameters for dynamic measure selection on overview and engagement charts.
6. Designed two dashboards: **User Acquisition Report (Overview)** and **User Engagement Report**, with KPI cards, trends and region/device breakdowns.

## Selected Tableau Calculations

### Current-month installs

```text
IF [Month] = [Months Parameter]
THEN [Total App Installs]
END
```

### Previous-month installs

```text
IF [Month] = [Months Parameter] - 1
THEN [Total App Installs]
END
```

### Month-over-month installs change

```text
(SUM([CM Installs]) - SUM([PM Installs]))
/ SUM([PM Installs])
```

### Sign-up and churn rates

```text
CM Sign-up Rate =
SUM([CM User Signups]) / SUM([CM Installs])

CM Churn Rate =
SUM([CM Uninstalls]) / SUM([CM User Signups])
```

The same current-month, previous-month and MoM pattern was applied to sign-ups, uninstalls, crashes, DAU, transactions and average time spent per user.

## Key Insights

- Monthly installs grew from approximately 1.67M in June to 1.98M in August (+19%).
- Sign-ups grew from approximately 1.08M to 1.21M (+13%); about 63% of installs converted to sign-ups.
- Average DAU increased from approximately 2,814 in June to 3,011 in August.
- Average time spent per user rose from approximately 96 to 100 minutes.
- Transactions dipped in July before recovering in August.
- App crashes increased from approximately 33.7K in June to 45.5K in August (+35%).
- iOS recorded more crashes than Android despite fewer installs, resulting in roughly twice the crash rate per install.
- The US was the largest market (approximately 29% of installs), while LATAM was the smallest.
- Android accounted for approximately 58% of installs and the majority of transactions.

## Recommendations

- Investigate the rise in crashes, prioritising the iOS app.
- Examine the gap between installs and sign-ups and simplify onboarding.
- Investigate the July transaction dip.
- Explore growth opportunities in smaller markets such as LATAM.

## Interactive Dashboard

[Open the Tableau Public workbook — User Acquisition and User Engagement](https://public.tableau.com/views/VendBridgeTableauProject/Overview?:language=en-GB&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

- [Download the Tableau workbook (.twbx)](files/VendBridge_Tableau_Project.twbx)
- [Tableau calculated fields](tableau/calculated-fields.txt)

The data was cleaned in Excel before loading it into Tableau.
