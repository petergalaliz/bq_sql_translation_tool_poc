-- Source view: [trans].[Dim_BusinessType]
-- Extracted from trans-Views.sql (BisonProcessDWH_PFS)
-- Dialect: T-SQL (SQL Server)

CREATE VIEW [trans].[Dim_BusinessType]  AS  select
        QSTQSPGRP#,
        --QSTQSPGRPMDT#,
        QSP#,
        QSTQSPGRP_QSPTYPE as QSPTYPE,
        (Select ltrim(CapCod_Desc) from BPA.CODCAPTION cc where  cc.CapCod_Table = 'ITS$QSP' and cc.CapCod_Field = 'QSPTYPE' and ltrim(rtrim(cc.CapCod_Value)) = QSTQSPGRP_QSPTYPE and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE'))) AS QSPTYPEDESC_GEN,
        'QSPTYPE'+'-'+QSTQSPGRP_QSPTYPE as QSPTYPEDESC_CCKEY,
        case when QSTQSPGRP_QSPISOFFER   = 'Y' then 'ISOFFER'
            when QSTQSPGRP_QSPISORDER   = 'Y' then 'ISORDER'
            when QSTQSPGRP_QSPISSETUPORDER = 'Y' then 'ISSETUPORDER'
            when QSTQSPGRP_QSPISDELIVERY  = 'Y' then 'ISDELIVERY'
            when QSTQSPGRP_QSPISINVOICE  = 'Y' then 'ISINVOICE'
            when QSTQSPGRP_QSPISCREDITNOTE = 'Y' then 'ISCREDITNOTE'
            when QSTQSPGRP_QSPISINTERNALORDER = 'Y' then 'ISINTERNALORDER'
            when QSTQSPGRP_QSPISPREPAYMENT = 'Y' then 'ISPREPAYMENT'
            when QSTQSPGRP_QSPISCONTRACT  = 'Y' then 'ISCONTRACT'
            when QSTQSPGRP_QSPISPROJECT  = 'Y' then 'ISPROJECT'
            when QSTQSPGRP_QSPISREQUEST  = 'Y' then 'ISREQUEST'
            when QSTQSPGRP_QSPISIMPORT  = 'Y' then 'ISIMPORT'
            --when QSTQSPGRP_QSPISSIMULATION = 'Y' then 'ISSIMULATION'
            else 'N/A'
        end as QSPSUBTYPECODE_GEN,
        'QSTQSPCODE'+'-IS'+
            case when QSTQSPGRP_QSPISOFFER   = 'Y' then 'ISOFFER'
                when QSTQSPGRP_QSPISORDER   = 'Y' then 'ISORDER'
                when QSTQSPGRP_QSPISSETUPORDER = 'Y' then 'ISSETUPORDER'
                when QSTQSPGRP_QSPISDELIVERY  = 'Y' then 'ISDELIVERY'
                when QSTQSPGRP_QSPISINVOICE  = 'Y' then 'ISINVOICE'
                when QSTQSPGRP_QSPISCREDITNOTE = 'Y' then 'ISCREDITNOTE'
                when QSTQSPGRP_QSPISINTERNALORDER = 'Y' then 'ISINTERNALORDER'
                when QSTQSPGRP_QSPISPREPAYMENT = 'Y' then 'ISPREPAYMENT'
                when QSTQSPGRP_QSPISCONTRACT  = 'Y' then 'ISCONTRACT'
                when QSTQSPGRP_QSPISPROJECT  = 'Y' then 'ISPROJECT'
                when QSTQSPGRP_QSPISREQUEST  = 'Y' then 'ISREQUEST'
                when QSTQSPGRP_QSPISIMPORT  = 'Y' then 'ISIMPORT'
                --when QSTQSPGRP_QSPISSIMULATION = 'Y' then 'ISSIMULATION'
                else 'N/A' 
            end as QSPSUBTYPECODE_CCKEY,
        case when QSTQSPGRP_QSPISOFFER = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISOFFER' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISORDER   = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISORDER' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISSETUPORDER = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISSETUPORDER' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISDELIVERY  = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISDELIVERY' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISINVOICE  = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISINVOICE' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISCREDITNOTE = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISCREDITNOTE' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISINTERNALORDER = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISINTERNALORDER' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISPREPAYMENT = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISPREPAYMENT' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISCONTRACT  = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISCONTRACT' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISPROJECT  = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISPROJECT' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISREQUEST  = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISREQUEST' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            when QSTQSPGRP_QSPISIMPORT  = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISIMPORT' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            --when QSTQSPGRP_QSPISSIMULATION = 'Y' then (Select CapCod_Desc from BPA.CODCAPTION cc where  cc.CapCod_Table = 'QSTQSPCODE' and cc.CapCod_Field = 'QSPISSIMULATION' and ltrim(rtrim(cc.CapCod_Lng))  = (Select LCLLOCALE from BPA.BASLCL where LCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')))
            else 'N/A'
        end as QSPSUBTYPEDESC_GEN,
        QSTQSPGRP_QSPCODE as QSPCODE,
        QSTQSPGRP_QSPOBJTRANSLATION_DE as QSPDESC_GEN,
        QSTQSPGRPCODE,
        QSTQSPGRPOBJTRANSLATION_DE as QSTQSPDESC_GEN,
        ((rtrim(isnull(QSTQSPGRPCODE,'#'))+'-')+ltrim(isnull(QSTQSPGRPOBJTRANSLATION_DE,'#'))) as QSTQSPGRPCODEDESC_GEN,
        QSTQSPGRP_QSPQTYVAL as QSPQTYVAL,
        case when QSTQSPGRP_QSPQTYVAL=2 then -1 else 1 end as QSPQTYVALFACTOR_GEN,
        ((rtrim(isnull(QSTQSPGRP_QSPCODE,'#'))+'-')+ltrim(isnull(QSTQSPGRP_QSPOBJTRANSLATION_DE, '#'))) as QSP_CODE_DESC, --MUR
        QSTQSPGRP_QSPFACTOR
from    BPA.VBI_D_BUSINESS_TYPE
where    MBAIDENTIFICATION='9999'
