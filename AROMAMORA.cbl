       >>SOURCE FORMAT FREE
identification division.
program-id. AROMAMORA.
environment division.
input-output section.
file-control.
    select sales-file assign to "SALES.dat"
        organization is line sequential.
    select customer-file assign to "CDF.dat"
        organization is line sequential.
    select oil-file assign to "ODF.dat"
        organization is line sequential.
    select report-file assign to "AROMAMORA-REPORT.txt"
        organization is line sequential.
data division.
file section.
fd sales-file.
01 sales-record pic x(12).
fd customer-file.
01 customer-record pic x(60).
fd oil-file.
01 oil-record pic x(27).
fd report-file.
01 report-record pic x(160).
working-storage section.
01 customer-table.
   05 customer-entry occurs 1000 times.
      10 c-id pic x(5).
      10 c-name pic x(25).
01 oil-table.
   05 oil-entry occurs 30 times.
      10 o-id pic x(3).
      10 o-name pic x(20).
      10 o-cost pic 9(4).
01 sales-table.
   05 sale-entry occurs 5000 times.
      10 s-customer pic x(25).
      10 s-oil pic x(20).
      10 s-ml pic 9(9).
      10 s-value pic 9(13)v99.
01 counts.
   05 customer-count binary-long value 0.
   05 oil-count binary-long value 0.
   05 sale-count binary-long value 0.
   05 i binary-long.
   05 j binary-long.
   05 k binary-long.
   05 page-number pic 9(4) value 0.
   05 page-line binary-long value 0.
01 sort-temp.
   05 temp-customer pic x(25).
   05 temp-oil pic x(20).
   05 temp-ml pic 9(9).
   05 temp-value pic 9(13)v99.
01 work-fields.
   05 found-customer pic x(25).
   05 found-oil pic x(20).
   05 current-customer pic x(25) value spaces.
   05 page-customer pic x(25) value spaces.
   05 group-customer pic x(25).
   05 group-oil pic x(20).
   05 detail-customer pic x(25).
   05 unit-ml binary-long.
   05 qty binary-long.
   05 cost-ml pic 9(4).
   05 line-ml pic 9(9).
   05 amount pic 9(13)v99.
   05 group-ml pic 9(9).
   05 group-value pic 9(13)v99.
   05 cust-qty pic 9(9) value 0.
   05 cust-value pic 9(13)v99 value 0.
   05 total-qty pic 9(9) value 0.
   05 total-value pic 9(13)v99 value 0.
01 display-fields.
   05 d-qty pic Z,ZZZ,ZZZ,ZZ9.
   05 d-value pic Z,ZZZ,ZZZ,ZZZ,ZZZ,ZZ9.99.
   05 d-total-qty pic Z,ZZZ,ZZZ,ZZ9.
   05 d-total-value pic Z,ZZZ,ZZZ,ZZZ,ZZZ,ZZ9.99.
   05 d-final-qty pic Z,ZZZ,ZZZ,ZZ9.
   05 d-final-value pic Z,ZZZ,ZZZ,ZZZ,ZZZ,ZZ9.99.
procedure division.
main.
    open input customer-file oil-file sales-file
    perform until 1 = 2
        read customer-file at end exit perform end-read
        if customer-record not = spaces
            add 1 to customer-count
            move customer-record(1:5) to c-id(customer-count)
            move customer-record(6:25) to c-name(customer-count)
        end-if
    end-perform
    perform until 1 = 2
        read oil-file at end exit perform end-read
        if oil-record(1:1) = "E"
            add 1 to oil-count
            move oil-record(1:3) to o-id(oil-count)
            move oil-record(4:20) to o-name(oil-count)
            move oil-record(24:4) to o-cost(oil-count)
        end-if
    end-perform
    perform until 1 = 2
        read sales-file at end exit perform end-read
        if sales-record(6:1) = "E"
            move spaces to found-customer found-oil
            perform varying i from 1 by 1 until i > customer-count
                if sales-record(1:5) = c-id(i)
                    move c-name(i) to found-customer
                    exit perform
                end-if
            end-perform
            perform varying j from 1 by 1 until j > oil-count
                if sales-record(6:3) = o-id(j)
                    move o-name(j) to found-oil
                    move o-cost(j) to cost-ml
                    exit perform
                end-if
            end-perform
            if found-customer = spaces or found-oil = spaces
                display "ERROR: Missing customer or oil details for sale: "
                    sales-record
                move 1 to return-code
                stop run
            end-if
            move 0 to unit-ml
            evaluate sales-record(9:1)
              when "1" move 2 to unit-ml
              when "2" move 5 to unit-ml
              when "3" move 9 to unit-ml
            end-evaluate
            if unit-ml = 0
                display "ERROR: Invalid essential-oil unit size in sale: "
                    sales-record
                move 1 to return-code
                stop run
            end-if
            if sale-count >= 5000
                display "ERROR: Sales table capacity exceeded."
                move 1 to return-code
                stop run
            end-if
            move sales-record(10:3) to qty
            compute line-ml = qty * unit-ml
            compute amount = line-ml * cost-ml / 100
            add 1 to sale-count
            move found-customer to s-customer(sale-count)
            move found-oil to s-oil(sale-count)
            move line-ml to s-ml(sale-count)
            move amount to s-value(sale-count)
        end-if
    end-perform
    close customer-file oil-file sales-file
    perform varying i from 1 by 1 until i >= sale-count
        move i to j
        add 1 to j
        perform until j > sale-count
            if s-customer(j) < s-customer(i)
                perform swap-sales
            else
                if s-customer(j) = s-customer(i)
                    if s-oil(j) < s-oil(i)
                        perform swap-sales
                    end-if
                end-if
            end-if
            add 1 to j
        end-perform
    end-perform
    open output report-file
    move 1 to page-number
    perform print-page-heading
    perform print-blank-line
    move "AROMAMORA PLC" to report-record
    perform emit-line
    move "ESSENTIAL OIL SALES REPORT" to report-record
    perform emit-line
    move "MONTHLY SALES" to report-record
    perform emit-line
    perform print-blank-line
    perform print-blank-line
    perform print-sales-heading
    move 1 to k
    perform until k > sale-count
        move s-customer(k) to group-customer
        move s-oil(k) to group-oil
        move 0 to group-ml group-value
        perform until k > sale-count
            if s-customer(k) = group-customer and s-oil(k) = group-oil
                add s-ml(k) to group-ml
                add s-value(k) to group-value
                add 1 to k
            else
                exit perform
            end-if
        end-perform
        if current-customer not = group-customer
            if current-customer not = spaces
                perform print-customer-total
            end-if
            move group-customer to current-customer
            move 0 to cust-qty cust-value
        end-if
        perform ensure-detail-page
        if page-customer not = group-customer
            move group-customer to page-customer
            move group-customer to detail-customer
        else
            move spaces to detail-customer
        end-if
        move group-ml to d-qty
        move group-value to d-value
        move spaces to report-record
        string detail-customer "  " group-oil "  "
            d-qty "  " d-value into report-record
        perform emit-line
        add group-ml to cust-qty total-qty
        add group-value to cust-value total-value
    end-perform
    if current-customer not = spaces
        perform print-customer-total
    end-if
    perform print-final-totals
    close report-file
    stop run.
swap-sales.
    move s-customer(i) to temp-customer
    move s-oil(i) to temp-oil
    move s-ml(i) to temp-ml
    move s-value(i) to temp-value
    move s-customer(j) to s-customer(i)
    move s-oil(j) to s-oil(i)
    move s-ml(j) to s-ml(i)
    move s-value(j) to s-value(i)
    move temp-customer to s-customer(j)
    move temp-oil to s-oil(j)
    move temp-ml to s-ml(j)
    move temp-value to s-value(j).
print-page-heading.
    move spaces to report-record
    if page-number = 1
        string "AROMAMORA PLC  ESSENTIAL OIL SALES  PAGE "
            page-number "  PROGRAMMER: BOBBA MANOJ" into report-record
        write report-record
    else
        string "AROMAMORA PLC  ESSENTIAL OIL SALES  PAGE "
            page-number "  PROGRAMMER: BOBBA MANOJ" into report-record
        write report-record after advancing page
    end-if
    move 1 to page-line
    move spaces to page-customer.
print-sales-heading.
    move "CUSTOMER NAME              OIL NAME               QTY SOLD (ML)       SALES VALUE"
        to report-record
    perform emit-line.
print-blank-line.
    move spaces to report-record
    perform emit-line.
emit-line.
    write report-record
    add 1 to page-line.
ensure-detail-page.
    if page-line >= 49
        add 1 to page-number
        perform print-page-heading
        perform print-blank-line
        perform print-blank-line
        perform print-sales-heading
        move 3 to page-line
    end-if.
print-customer-total.
    perform print-blank-line
    move spaces to report-record
    string "CUSTOMER TOTALS FOR " current-customer into report-record
    perform emit-line
    move cust-qty to d-total-qty
    move cust-value to d-total-value
    move spaces to report-record
    string "  TOTAL QUANTITY SOLD (ML): " d-total-qty
        into report-record
    perform emit-line
    move spaces to report-record
    string "  TOTAL SALES VALUE: " d-total-value
        into report-record
    perform emit-line.
print-final-totals.
    perform print-blank-line
    perform print-blank-line
    move "OVERALL TOTALS" to report-record
    perform emit-line
    move total-qty to d-final-qty
    move total-value to d-final-value
    move spaces to report-record
    string "TOTAL QUANTITY SOLD (ML): " d-final-qty
        into report-record
    perform emit-line
    move spaces to report-record
    string "TOTAL SALES VALUE: " d-final-value
        into report-record
    perform emit-line.
