-- =============================================================================
-- BigQuery DDL for source tables (dummy schema)
-- Project: peter-gal-sandbox
-- Dataset: d07_poc
-- =============================================================================
-- These tables mirror the T-SQL source schema `BPA.*` from BisonProcessDWH_PFS.
-- Column names and types are derived from:
--   1. Direct analysis of trans-Views.sql (the 6 target views)
--   2. VBI_*_PFB.sql files (13 samples showing source-table structure)
--   3. Bison documentation PDFs (CODCAPTION columns)
--
-- Naming: BPA.XYZ  →  d07_poc.BPA_XYZ
-- (The dot in `BPA.XYZ` is not a legal BQ identifier, so we flatten to underscore.
--  The Translator output will need a simple global replace BPA.  ->  d07_poc.BPA_
--  as part of post-processing. This is documented as a known fixup step.)
--
-- Type choices are conservative: STRING for codes, NUMERIC for amounts,
-- DATETIME for timestamps. The goal is schema compatibility, not fidelity.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. BPA.BASLCL — locale master (used by 51 views)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_BASLCL` (
  `LCL#` STRING NOT NULL OPTIONS(description="locale primary key"),
  LCLLOCALE STRING NOT NULL OPTIONS(description="locale code e.g. DE, FR, EN"),
  LCLDESCRIPTION STRING
);

-- -----------------------------------------------------------------------------
-- 2. BPA.OBJOBJTRL — object translations (used by 42 views)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_OBJOBJTRL` (
  `OBJTRLOBJ#` STRING NOT NULL OPTIONS(description="object being translated"),
  `OBJTRLLCL#` STRING NOT NULL OPTIONS(description="locale key -> BASLCL"),
  OBJTRLIDENT STRING OPTIONS(description="translated identifier/text")
);

-- -----------------------------------------------------------------------------
-- 3. BPA.CODCAPTION — caption lookup (used by 13 views, esp. Dim_BusinessType)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_CODCAPTION` (
  CapCod_Table STRING NOT NULL OPTIONS(description="table name e.g. 'QSTQSPCODE'"),
  CapCod_Field STRING NOT NULL OPTIONS(description="field name e.g. 'QSPTYPE'"),
  CapCod_Value STRING NOT NULL OPTIONS(description="value being captioned"),
  CapCod_Lng STRING NOT NULL OPTIONS(description="language e.g. 'DE'"),
  CapCod_Desc STRING OPTIONS(description="caption/description text")
);

-- -----------------------------------------------------------------------------
-- 4. BPA.CODCTR — country code master (used by Dim_Country, Dim_Address)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_CODCTR` (
  `CTR#` STRING NOT NULL OPTIONS(description="country primary key"),
  CTRCODE STRING,
  CTRISOCODE STRING OPTIONS(description="ISO 3166 e.g. CHE, DEU, FRA")
);

-- -----------------------------------------------------------------------------
-- 5. BPA.MATPRDACC — product accounting moves (used by Dim_StockMoveTime)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_MATPRDACC` (
  `PRDACC#` STRING NOT NULL,
  PRDACCMOVDATETIME DATETIME OPTIONS(description="stock movement datetime")
);

-- -----------------------------------------------------------------------------
-- 6. BPA.ADRADR — address master (used by Dim_Address)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_ADRADR` (
  `ADR#` STRING NOT NULL,
  `ADRMDT#` STRING,
  `ADRPER#` STRING,
  `ADRADRLOC#` STRING,
  ADRIDENTIFICATION STRING,
  ADRNUMBER STRING
);

-- -----------------------------------------------------------------------------
-- 7. BPA.ADRADRLOC — address location details (used by Dim_Address)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_ADRADRLOC` (
  `ADRLOC#` STRING NOT NULL,
  `ADRLOCCTR#` STRING,
  ADRLOCIDENTIFICATION STRING,
  ADRLOCZIPCODE STRING,
  ADRLOCCITY STRING,
  ADRLOCSTREET STRING,
  ADRLOCBUILDING STRING,
  ADRLOCPOSTOFFICEBOX STRING,
  ADRLOCLINE1 STRING,
  ADRLOCLINE2 STRING,
  ADRLOCLINE3 STRING,
  ADRLOCLOCNUMBER STRING
);

-- -----------------------------------------------------------------------------
-- 8. BPA.ADRPER — person details (used by Dim_Address)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_ADRPER` (
  `PER#` STRING NOT NULL,
  PERNAME STRING,
  PERFIRSTNAME STRING,
  PERADDNAME STRING,
  PERTITLE STRING,
  PERIDENTIFICATION STRING,
  PERNUMBER STRING,
  PERCOMMENT STRING,
  PERMEMBERTYPE STRING,
  PERMEMBERNUMBER STRING
);

-- -----------------------------------------------------------------------------
-- 9. BPA.OBJOBJTXT — object text/notes (used by Dim_Address)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_OBJOBJTXT` (
  `OBJTXTOBJ#` STRING NOT NULL,
  `OBJTXTLCL#` STRING,
  OBJTXTTEXT STRING
);

-- -----------------------------------------------------------------------------
-- 10. BPA.VBI_D_ADDRESS — pre-aggregated address view (used by Dim_Address)
-- Note: The real object is an Oracle-side view. Modeled as BQ table for test.
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_VBI_D_ADDRESS` (
  `ADR#` STRING NOT NULL,
  `PER#` STRING,
  `ADRLOC#` STRING,
  `CTR#` STRING,
  ADRIDENTIFICATION STRING,
  ADRNUMBER STRING,
  PERNAME STRING,
  PERFIRSTNAME STRING,
  ADRLOCZIPCODE STRING,
  ADRLOCCITY STRING,
  ADRLOCSTREET STRING,
  CTRCODE STRING,
  CTRISOCODE STRING
);

-- -----------------------------------------------------------------------------
-- 11. BPA.VBI_D_USER_SALESREP_ASS_PFB — salesrep assignments (Dim_Aussendienst)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_VBI_D_USER_SALESREP_ASS_PFB` (
  `USR#` STRING NOT NULL,
  `ORGFNCASSOBJ#` STRING,
  `PLT#` STRING
);

-- -----------------------------------------------------------------------------
-- 12. BPA.VBI_D_VAT_PFB — VAT master with translations (Dim_VAT)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_VBI_D_VAT_PFB` (
  `VAT#` STRING NOT NULL,
  VATCODE STRING,
  VATOBJTRANSLATION_DE STRING,
  VATOBJTRANSLATION_FR STRING
);

-- -----------------------------------------------------------------------------
-- 13. BPA.VBI_D_BUSINESS_TYPE — business type master (Dim_BusinessType)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_VBI_D_BUSINESS_TYPE` (
  `QSTQSPGRP#` STRING NOT NULL,
  `QSTQSPGRPMDT#` STRING,
  `QSP#` STRING,
  QSTQSPGRP_QSPTYPE STRING,
  QSTQSPGRP_QSPISOFFER STRING,
  QSTQSPGRP_QSPISORDER STRING,
  QSTQSPGRP_QSPISSETUPORDER STRING,
  QSTQSPGRP_QSPISDELIVERY STRING,
  QSTQSPGRP_QSPISINVOICE STRING,
  QSTQSPGRP_QSPISCREDITNOTE STRING,
  QSTQSPGRP_QSPISINTERNALORDER STRING,
  QSTQSPGRP_QSPISPREPAYMENT STRING,
  QSTQSPGRP_QSPISCONTRACT STRING,
  QSTQSPGRP_QSPISPROJECT STRING,
  QSTQSPGRP_QSPISREQUEST STRING,
  QSTQSPGRP_QSPISIMPORT STRING,
  QSTQSPGRP_QSPISSIMULATION STRING,
  QSTQSPGRP_QSPCODE STRING,
  QSTQSPGRP_QSPOBJTRANSLATION_DE STRING,
  QSTQSPGRPCODE STRING,
  QSTQSPGRPOBJTRANSLATION_DE STRING,
  QSTQSPGRP_QSPQTYVAL NUMERIC,
  QSTQSPGRP_QSPFACTOR NUMERIC,
  MBAIDENTIFICATION STRING
);

-- -----------------------------------------------------------------------------
-- (Optional) Additional tables referenced only in commented code:
-- BPA.CODVAT, BPA.CODVATRAT, BPA.BASORGFNC, BPA.BASORGFNCASS,
-- BPA.BASUSR, BPA.BASUSRFNC, BPA.MATPLT
-- We create minimal stubs for these so the Translator output can parse —
-- even if the queries are in comments, parsers sometimes look at them.
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_CODVAT` (
  `VAT#` STRING NOT NULL,
  VATCODE STRING
);

CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_CODVATRAT` (
  `VATRAT#` STRING NOT NULL,
  `VATRATVAT#` STRING,
  VATRATRATE NUMERIC,
  VATRATVALIDFROM STRING
);

CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_BASORGFNC` (
  `ORGFNC#` STRING NOT NULL,
  ORGFNCCODE STRING
);

CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_BASORGFNCASS` (
  `ORGFNCASS#` STRING NOT NULL,
  `ORGFNCASSORGFNC#` STRING,
  `ORGFNCASSUSRFNC#` STRING,
  `ORGFNCASSOBJ#` STRING
);

CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_BASUSR` (
  `USR#` STRING NOT NULL,
  USRCODE STRING
);

CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_BASUSRFNC` (
  `USRFNC#` STRING NOT NULL,
  `USRFNCUSR#` STRING
);

CREATE OR REPLACE TABLE `peter-gal-sandbox.d07_poc.BPA_MATPLT` (
  `PLT#` STRING NOT NULL,
  PLTCODE STRING
);
