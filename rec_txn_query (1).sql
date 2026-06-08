SELECT DISTINCT
    'Q4' query_source,
    jtdf.bill_to_location_id bill_site,
    jtdf.ship_to_location_id ship_site,
    poh.segment1 order_number,
    -- rcv.organization_id org_id, -- OLD
    (SELECT lod.OPERATING_UNIT
    FROM apps.xxfmgl_legal_org_definitions lod
    WHERE lod.inv_org_id = rcv.organization_id
    ) org_id,   -- new logic
    (SELECT flv.description
    FROM apps.fnd_lookup_values flv
    WHERE 1=1
    AND flv.lookup_type = 'XXNEO_IRIS_GSTINS_LKP'
    AND flv.meaning = seller_dtls.seller_gstin
    ) userGstin,
    null pobCode,
    'O' supplyType,
     CASE
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'OVERSEAS-CUSTOMER'
        THEN
           'INTER'
        WHEN (buyer_dtls.buyer_gstin IS NULL 
                OR upper(buyer_dtls.buyer_gstin) = 'UNREGISTERED'
                OR upper(buyer_dtls.buyer_gstin) = 'URP')
            AND (SUBSTR (jtl.first_party_primary_reg_num, 0, 2) 
                = (SELECT flv.lookup_code
                    FROM apps.fnd_lookup_values flv
                    WHERE flv.lookup_type = 'XXNEO_GST_STATE_CODES' 
                    AND flv.enabled_flag = 'Y' 
                    AND upper(flv.meaning) = upper(buyer_dtls.state)
                    AND sysdate BETWEEN flv.start_date_active AND NVL(flv.end_date_active, sysdate + 1)
                    )
                )
        THEN 'INTRA'
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) <> 'OVERSEAS-CUSTOMER'
            AND upper(buyer_dtls.buyer_gstin) <> 'UNREGISTERED' 
            AND upper(buyer_dtls.buyer_gstin) <> 'URP' 
            AND (SUBSTR (jtl.first_party_primary_reg_num, 0, 2) <> SUBSTR (buyer_dtls.buyer_gstin, 0, 2))
        THEN 'INTER'
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) <> 'OVERSEAS-CUSTOMER'
            AND upper(buyer_dtls.buyer_gstin) <> 'UNREGISTERED' 
            AND upper(buyer_dtls.buyer_gstin) <> 'URP' 
            AND (SUBSTR (jtl.first_party_primary_reg_num, 0, 2) = SUBSTR (buyer_dtls.buyer_gstin, 0, 2))
        THEN 'INTRA'
        ELSE
           'INTER'
     END ntr,
    'RI' docType,
    CASE WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) <> 'OVERSEAS-CUSTOMER'
            AND upper(buyer_dtls.buyer_gstin) <> 'UNREGISTERED' 
            AND upper(buyer_dtls.buyer_gstin) <> 'URP' 
        THEN 'B2B'
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'OVERSEAS-CUSTOMER'
        THEN 'B2B'
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'UNREGISTERED'
            OR upper(buyer_dtls.buyer_gstin) = 'URP' 
        THEN 'B2C'
        ELSE 'B2C' 
    END catg,
    'O' dst,
    'REG' trnTyp,
    rcv.request_id docId,
    rcv.attribute12 docNo,
    TO_CHAR (jtl.trx_date, 'DD-MM-YYYY') dt,
    'RTV_SHIPMENTS' doc_source,
    null refinum,
    null refidt,
    null rchrg,
    CASE 
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'OVERSEAS-CUSTOMER'
        THEN '96'
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'UNREGISTERED'
            OR upper(buyer_dtls.buyer_gstin) = 'URP' 
        THEN SUBSTR (buyer_dtls.buyer_gstin, 0, 2) 
        ELSE SUBSTR (buyer_dtls.buyer_gstin, 0, 2) 
    END pos,
    null diffprcnt,
    null etin,
    (SELECT flv.description
    FROM apps.fnd_lookup_values flv
    WHERE 1=1
    AND flv.lookup_type = 'XXNEO_IRIS_GSTINS_LKP'
    AND flv.meaning = seller_dtls.seller_gstin
    ) sgstin,
    seller_dtls.seller_lglnm strdNm,
    seller_dtls.seller_lglnm slglNm,
    seller_dtls.address1 sbnm,
    seller_dtls.address2 sflno,
    NVL(seller_dtls.city, 'NOT AVAILABLE') sloc,
    seller_dtls.city sdst,
    SUBSTR (seller_dtls.seller_gstin, 0, 2) sstcd,
    REGEXP_REPLACE (seller_dtls.postal_code, '[^0-9]', '') spin,
    null sph,
    null sem,
    CASE 
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'OVERSEAS-CUSTOMER'
        THEN 'URP'
        WHEN buyer_dtls.buyer_gstin IS NULL 
            OR upper(buyer_dtls.buyer_gstin) = 'UNREGISTERED'
            OR upper(buyer_dtls.buyer_gstin) = 'URP'
        THEN 'URP'
        ELSE buyer_dtls.buyer_gstin 
    END bgstin,
    buyer_dtls.party_name btrdnm,
    buyer_dtls.party_name blglnm,
    buyer_dtls.address1 bbnm,
    buyer_dtls.address2 bflno,
    NVL(buyer_dtls.city,'NOT AVAILABLE') bloc,
    buyer_dtls.state bdst,
    CASE 
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'OVERSEAS-CUSTOMER'
        THEN '96'
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'UNREGISTERED'
            OR upper(buyer_dtls.buyer_gstin) = 'URP' 
        THEN SUBSTR (buyer_dtls.buyer_gstin, 0, 2) 
        ELSE SUBSTR (buyer_dtls.buyer_gstin, 0, 2) 
    END bstcd,
    CASE 
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'OVERSEAS-CUSTOMER'
        THEN '999999'
        ELSE REGEXP_REPLACE (buyer_dtls.postal_code, '[^0-9]', '') 
    END bpin,
    NULL bph,
    NULL bem,
    NULL dgstin,
    NULL dtrdnm,
    NULL dlglnm,
    NULL dbnm,
    NULL dflno,
    NULL dloc,
    NULL ddst,
    NULL dstcd,
    NULL dpin,
    NULL dph,
    NULL dem,
    NULL togstin,
    NULL totrdnm,
    NULL tolglnm,
    NULL tobnm,
    NULL toflno,
    NULL toloc,
    NULL todst,
    NULL tostcd,
    NULL topin,
    NULL toph,
    NULL toem,
    NULL sbnum,
    NULL sbdt,
    NULL port,
    CASE 
        WHEN buyer_dtls.buyer_gstin IS NOT NULL 
            AND upper(buyer_dtls.buyer_gstin) = 'OVERSEAS-CUSTOMER' 
        THEN buyer_dtls.country
        ELSE NULL
    END cntcd,
    NULL forcur,
    NULL invforcur,
    NULL taxSch,
    'Supply' subSplyTyp,
    0 totinvval, -- Being calculated as a sum of the line amounts during API Payload preparation
    0 totdisc,
    0 totfrt,
    0 totins,
    0 totpkg,
    0 totothchrg,
    0 tottxval, -- Being calculated as a sum of the line amounts during API Payload preparation
    0 totiamt, -- Being calculated as a sum of the line amounts during API Payload preparation
    0 totcamt, -- Being calculated as a sum of the line amounts during API Payload preparation
    0 totsamt, -- Being calculated as a sum of the line amounts during API Payload preparation
    0 totcsamt, -- Being calculated as a sum of the line amounts during API Payload preparation
    0 totstcsamt, -- Being calculated as a sum of the line amounts during API Payload preparation
    0 rndoffamt, -- Being calculated as a sum of the line amounts during API Payload preparation
--    invRmk,
--    invStDt,
--    invEndDt,
--    oinum,
--    oidt,
--    othRefNo,
--    raref,
--    radt,
--    tendref,
--    contref,
--    extref,
--    projref,
--    poref,
--    porefdt,
--    payNm,
--    acctdet,
--    mode,
--    ifsc,
--    payTerm,
--    payInstr,
--    crTrn,
--    dirDr,
--    crDay,
--    balAmt,
--    paidAmt,
--    payDueDt,
--    tcsrt,
--    tcsamt,
--    pretcs,
--    expduty,
--    templateName,
--    pa,
--    paymode,
--    trid,
--    rapd,
    null mc
FROM 
    ja.jai_tax_lines                    jtl,
    apps.po_headers_all                 poh,
    apps.rcv_shipment_headers           rsh,
    apps.rcv_transactions               rcv,
    apps.jai_tax_det_factors            jtdf,
    apps.rcv_shipment_lines             rsl,
    apps.mtl_system_items_b             msi,
--    apps.xxfmgl_legal_org_definitions   lod, -- NEW TABLE JOIN
    (SELECT
        haou.organization_id,
        jpr.party_reg_id,
        jpr.party_id,
        jpr.party_site_id,
        loc_from.location_code seller_lglnm,
        loc_from.location_id,
        loc_from.address_line_1 address1,
        loc_from.address_line_2 address2,
        loc_from.address_line_3 address3,
        loc_from.town_or_city city,
        (SELECT
            flv.meaning
        FROM
            ja.jai_party_reg_lines jprl,
            apps.fnd_lookup_values flv,
            ja.jai_regimes jr
        WHERE 1 = 1
            AND jprl.party_reg_id = jpr.party_reg_id
            AND nvl(jprl.effective_to, sysdate) >= sysdate
            AND upper(jprl.registration_type_code) = 'GST'
            AND substr(jprl.registration_number,0,2) = flv.lookup_code
            AND flv.lookup_type = 'XXNEO_GST_STATE_CODES' 
            AND flv.enabled_flag = 'Y' 
            AND sysdate BETWEEN flv.start_date_active AND NVL(flv.end_date_active, sysdate + 1)                  
            AND jprl.regime_id = jr.regime_id
            AND upper(jr.regime_code) = 'GST-INDIA'
        ) state,
        loc_from.country,
        regexp_replace(loc_from.postal_code, '[^0-9]', '') postal_code,
        (SELECT
            flv.lookup_code
        FROM
            ja.jai_party_reg_lines jprl,
            apps.fnd_lookup_values flv,
            ja.jai_regimes jr
        WHERE 1 = 1
            AND jprl.party_reg_id = jpr.party_reg_id
            AND nvl(jprl.effective_to, sysdate) >= sysdate
            AND upper(jprl.registration_type_code) = 'GST'
            AND substr(jprl.registration_number,0,2) = flv.lookup_code
            AND flv.lookup_type = 'XXNEO_GST_STATE_CODES' 
            AND flv.enabled_flag = 'Y' 
            AND sysdate BETWEEN flv.start_date_active AND NVL(flv.end_date_active, sysdate + 1)
            AND upper(jr.regime_code) = 'GST-INDIA'
        ) seller_pos,
        (
            SELECT
                MIN(jprl.registration_number)
            FROM
                ja.jai_party_reg_lines jprl,
                ja.jai_regimes jr
            WHERE
                    1 = 1
                AND jprl.party_reg_id = jpr.party_reg_id
                AND jprl.regime_id = jr.regime_id
                AND nvl(jprl.effective_to, sysdate) >= sysdate
                AND upper(jprl.registration_type_code) = 'GST'
                AND jr.regime_name = 'GST-India'
        ) seller_gstin
     FROM 
        hr.hr_all_organization_units haou,
        hr.hr_locations_all loc_from,
        ja.jai_party_regs jpr
    WHERE 1=1
        and haou.location_id = loc_from.location_id
        and haou.location_id = jpr.party_site_id
        and haou.organization_id = jpr.party_id
        and jpr.party_type_code in ('IO','OU')
    ) seller_dtls,
    (SELECT 
        aps.vendor_id,
        aps.vendor_name party_name,
        apss.vendor_site_id,
        hzl.location_id,
        hzl.address1,
        hzl.address2,
        hzl.city,
        hzl.country,
        (SELECT
            flv.meaning
        FROM
            ja.jai_party_reg_lines jprl,
            apps.fnd_lookup_values flv,
            ja.jai_regimes jr
        WHERE 1 = 1
            AND jprl.party_reg_id = jpr.party_reg_id
            AND nvl(jprl.effective_to, sysdate) >= sysdate
            AND upper(jprl.registration_type_code) = 'GST'
            AND substr(jprl.registration_number,0,2) = flv.lookup_code
            AND flv.lookup_type = 'XXNEO_GST_STATE_CODES' 
            AND sysdate BETWEEN flv.start_date_active AND NVL(flv.end_date_active, sysdate + 1)                  
            AND jprl.regime_id = jr.regime_id
            AND upper(jr.regime_code) = 'GST-INDIA'
        ) state,
        (SELECT jprl.registration_number
        FROM
            ja.jai_party_reg_lines jprl,
            ja.jai_regimes jr
        WHERE  1 = 1
            AND jpr.party_reg_id = jprl.party_reg_id
            AND jprl.regime_id = jr.regime_id
            AND NVL (jprl.effective_to, SYSDATE) >= SYSDATE
            AND jpr.party_type_code IN ('THIRD_PARTY_SITE', 'THIRD_PARTY')
            AND jprl.registration_type_code = 'GST'
            AND upper(jr.regime_code) = 'GST-INDIA'
        ) buyer_gstin,
        REGEXP_REPLACE (hzl.postal_code, '[^0-9]', '') postal_code
    FROM 
        apps.ap_suppliers aps,
        apps.ap_supplier_sites_all apss,
        apps.hz_locations hzl,
        ja.jai_party_regs jpr
    WHERE     1 = 1
          AND aps.vendor_id = apss.vendor_id
          AND apss.location_id = hzl.location_id
          AND aps.vendor_id = jpr.party_id
          AND apss.vendor_site_id = jpr.party_site_id
    ) buyer_dtls
WHERE 1=1
--    AND lod.inv_org_id = rcv.organization_id -- new logic
    AND rsh.shipment_header_id = jtl.trx_id
    AND rsl.shipment_line_id = jtl.trx_line_id
    AND jtl.det_factor_id = jtdf.det_factor_id
    AND exists
    (SELECT 1
    FROM 
        apps.rcv_transactions rcv1
    WHERE 1=1
        AND rcv1.shipment_header_id = rcv.shipment_header_id
        AND rcv1.shipment_line_id = rcv.shipment_line_id
        AND rcv1.transaction_type = 'RECEIVE'
    )
    AND upper(rcv.transaction_type) = upper('RETURN TO VENDOR')
    AND upper(rcv.attribute1) in ('ACTUAL', 'SHORT SUPPLY')
    AND poh.po_header_id = rcv.po_header_id
    AND jtdf.trx_loc_line_id = rcv.transaction_id
    AND upper(jtdf.trx_type) = upper('RETURN TO VENDOR')
    AND rsh.shipment_header_id = rcv.shipment_header_id
    AND rsh.shipment_header_id = rsl.shipment_header_id
    AND rcv.shipment_line_id = rsl.shipment_line_id
    AND msi.inventory_item_id = rsl.item_id
    AND rsh.ship_to_org_id = msi.organization_id
    AND rsh.ship_to_org_id = rcv.organization_id
    AND rcv.organization_id = seller_dtls.organization_id
    AND rsh.vendor_id = buyer_dtls.vendor_id
    AND poh.vendor_site_id = buyer_dtls.vendor_site_id
    AND jtl.entity_code = 'RCV_TRANSACTION'
    AND jtl.application_id = 707
    AND rcv.invoice_status_code = 'INVOICED'
    AND rcv.attribute12 = '5926000002' -- # Param
;
