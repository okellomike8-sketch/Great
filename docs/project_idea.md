## THE TEAM MEMBERS

| Name           | Registration Number | Role            |
|----------------|---------------------|-----------------|
| Okello Mike    | 241-22302-7601        | Back End Lead   |
| Napoli George  | 242-22302-7692         | Front End Lead  |
| Mafabi Salma   | 241-22302-7431        | Systems Analyst |

## Problem Statement
In correctional facilities across Uganda, inmates rely on personal trust accounts—funded by family deposits or authorized allowances—to buy daily essentials from the prison canteen, pay court fines, or cover medical copays. Currently, prison welfare and canteen officers manage these funds using manual paper ledgers and physical receipt books, which creates several operational challenges:

Delayed Balance Verification: Canteen officers must manually flip through ledger pages to check whether an inmate has enough funds before issuing goods.

High Risk of Overdrafts and Calculation Errors: Manual addition and subtraction frequently lead to inaccurate balances or inmates spending beyond their deposited funds.

Lack of Accountability and Audit Trails: Paper records do not automatically track which officer accessed the system, from what device, or at what exact time.

Tedious Financial Reporting: Compiling total deposits, withdrawals, and net trust balances across all inmates takes significant time and effort.   
MOBILE APP REPORT.docx

## Project Idea
The Inmate Financial & Prison Canteen Management System (Prisons Service Canteen) is a cross-platform mobile and desktop application built with Flutter and Firebase (with local SQLite support) that digitizes inmate trust fund accounting and integrates a full point-of-sale (POS) prison canteen catalog priced in Uganda Shillings (UGX).   
MOBILE APP REPORT.docx

## What It Does
The application streamlines and secures inmate financial management through the following core functions:

Officer Authentication & Audit Logging: Restricts access to authenticated prison officers via Firebase Authentication and automatically records every login event (email, timestamp, and device platform) to a cloud audit log (login_logs).

Inmate Registration & Directory: Registers inmates with unique, auto-capitalized IDs to prevent duplicates and provides a real-time searchable directory filtered by ID, full name, or cell number.

Trust Fund Transactions & Overdraft Prevention: Handles deposits, commissary withdrawals, court fines, restitution, and medical copays while dynamically checking an inmate's live balance to block any deduction that exceeds available funds.

Digital Prison Canteen (Commissary POS): Features a catalog of 137 standardized items across 7 categories with category filtering, real-time search, cart quantity controls, automatic UGX total calculation, balance verification, and itemized receipt generation saved directly to the transaction ledger.

Balance Inquiry & Transaction History: Allows officers to look up any inmate's net balance and full chronological statement, as well as view a facility-wide feed of all deposits and deductions.

Automated Financial Reporting: Continuously aggregates facility transactions to display executive summary cards for Total Deposits, Total Withdrawals & Fines, Net Prison Trust Balance, and Total Recorded Transactions.   
MOBILE APP REPORT.docx