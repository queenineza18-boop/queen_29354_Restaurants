# Restaurant Order and Sales Tracking System (ROSTS)

Name: Queen Ineza
id:29354 
Phase 0

## How this log was built

Each entry below was opened and read before it was written down: papers through their
abstract and introduction, the statistic on the producer's own page, the existing system on
the vendor's product page, the dataset by downloading its files and counting the rows, the
technical reference in Oracle's 19c manual. Where a source was only read as an abstract, the
entry says so. No source here is cited from memory, and no citation was written before the
page was open.

The previous version of this file (`Reseach_log.md`) is deleted: it listed "ResearchGate
Link", "IJIRT Link", "NISR Rwanda" and "Kaggle" as links, and at least one entry
("Islama et al., 2024, Restaurant Order Management System") could not be located at all.
A citation that cannot be opened is not evidence, and the assignment treats an unread
reference as plagiarism.



## 1. Memis Kocaman, E. (2021) — research paper

**Reference.** Memis Kocaman, E. (2021). Operational effects of using restaurant management
system: An assessment according to business features. *International Journal of Gastronomy
and Food Science, 25*, 100408. https://doi.org/10.1016/j.ijgfs.2021.100408

**Type.** Peer-reviewed research paper (Elsevier, Scopus-indexed journal).
**Link.** https://doi.org/10.1016/j.ijgfs.2021.100408 — abstract, highlights and introduction read.

**Key finding.** A structured questionnaire answered by 385 restaurant employees shows that
where a Restaurant Management System (RMS) is used, staff report that it facilitated
operations management, increased sales and produced a more standard service (p < 0.05).
Staff in restaurants without an RMS scored higher on "the system is difficult to use", and
**all** participants agreed that the technical cost of an RMS is high. The positive effect on
operations and sales is strongest in chain restaurants and weakest in restaurants with ten or
fewer staff, so business size drives the need for — and the return on — such a system.

**Gap it shows.** The paper measures the *perception* of existing commercial systems. 
**What it changes in this design.** Two decisions. (1) The interface must be thin and free —
Oracle APEX in a browser, no per-terminal licence — because the cost of the system is what
small operators object to. (2) The rules must be enforced in the database, so that the value
the paper measures (fewer errors, standard service) does not depend on every cashier using
the screen correctly.

**Gap it shows.** The manual defines the mechanism and the restrictions, not the restaurant
rules; it is also the reason several planned rules must be split across `BEFORE` (price and
total computation) and `AFTER` (stock movement, audit), and why a rule that needs a subquery
must be implemented in a procedure call instead of a `WHEN` clause.

**What it changes in this design.** The trigger set is fixed: `trg_line_price` and
`trg_order_totals` are `BEFORE … FOR EACH ROW` because they write `:NEW`; `trg_line_stock`,
`trg_price_audit` and `trg_order_audit` are `AFTER … FOR EACH ROW`; the mutating-table
problem (`ORDERS` trigger reading `ORDERS`) is avoided by computing totals from `ORDER_LINE`
and by keeping cross-row checks in the package.


## Mapping to the assignment's source requirements

| Required | Provided |
| --- | --- |
| At least 2 research papers | Memis Kocaman (2021); Zamora Saltos & Rodríguez Borges (2024) |
| 1 report or statistic | NISR Establishment Census 2023 |
| 1 existing system | Oracle Simphony restaurant POS |
| 1 dataset | Engel et al. (2026), Mendeley Data, CC BY 4.0 |
| 1 technical source | Oracle 19c `CREATE TRIGGER` reference |

## What the research changes about the design (summary)

1. **Rules in the database, not the screen** — the value a management system delivers is
   eroded when the application is the only enforcement point (Memis Kocaman, 2021).
2. **Recipe-level stock, deducted by the sale** — perishability and shrinkage are the real
   inventory problem (Zamora Saltos & Rodríguez Borges, 2024).
3. **One cashier, one screen, no administrator** — 92.2 % of Rwandan establishments are
   micro-enterprises (NISR, 2024).
4. **Dashboard and order screen are mandatory** — a commercial POS already sets that
   expectation (Oracle, 2026b).
5. **Flat receipts must be normalised** into orders, lines and payments, and derived tables
   must be declared as derived (Engel et al., 2026).
6. **`BEFORE` for computation, `AFTER` for consequences** — the trigger timing is not a
   style choice, it is what the engine permits (Oracle, 2026a).

## Sources checked and rejected

 *"Islama, M. A., et al. (2024). Restaurant Order Management System. ResearchGate"* — listed
  in the deleted log with no DOI and no URL; not locatable, therefore not cited.
 Kaggle "Restaurant Sales Data" (rohitgrewal) — no author, no version, and the licence field
  reads "Database: Open Database, Contents: Database Contents"; the deposit gives no
  provenance for the sales rows, so it cannot support a claim about real restaurant trade.
   *Databasesample.com* restaurant sample database (CC0, 23 tables, 2,321 rows) — downloaded
  and inspected; the publisher states the rows are generated, "nothing was sampled from
  anything real". Useful for practising SQL, not evidence, so it is not the data source.
OpenAIRE/Google Scholar hits behind a paywall with no readable abstract — not cited.


  

