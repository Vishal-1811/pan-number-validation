-- PAN Number Validation Project --

-- Stage Table
drop table if exists stg_pan_numbers_dataset;
create table stg_pan_numbers_dataset
(
    pan_number text
);

-- 1. Missing Data
select * from stg_pan_numbers_dataset where pan_number is null; 

-- 2. Duplicates
select pan_number, count(1) 
from stg_pan_numbers_dataset 
where pan_number is not null
group by pan_number
having count(1) > 1; 

-- 3. Trim spaces
select *
from stg_pan_numbers_dataset 
where pan_number <> trim(pan_number);

-- 4. Case correction
select *
from stg_pan_numbers_dataset 
where pan_number <> upper(pan_number);

-- Cleaned Table
create table pan_numbers_dataset_cleaned as
select distinct upper(trim(pan_number)) as pan_number
from stg_pan_numbers_dataset 
where pan_number is not null
and TRIM(pan_number) <> '';

-- Function: Adjacent repetition
create or replace function fn_check_adjacent_repetition(p_str text)
returns boolean
language plpgsql
as $$
begin
    for i in 1 .. (length(p_str) - 1) loop
        if substring(p_str, i, 1) = substring(p_str, i+1, 1) then 
            return true;
        end if;
    end loop;
    return false;
end;
$$;

-- Function: Sequential characters
create or replace function fn_check_sequence(p_str text)
returns boolean
language plpgsql
as $$
begin
    for i in 1 .. (length(p_str) - 1) loop
        if ascii(substring(p_str, i+1, 1)) - ascii(substring(p_str, i, 1)) <> 1 then 
            return false;
        end if;
    end loop;
    return true;
end;
$$;

-- View: Valid / Invalid PANs
create or replace view vw_valid_invalid_pans as 
with cte_cleaned_pan as (
    select distinct upper(trim(pan_number)) as pan_number
    from stg_pan_numbers_dataset 
    where pan_number is not null
    and TRIM(pan_number) <> ''
),
cte_valid_pan as (
    select *
    from cte_cleaned_pan
    where fn_check_adjacent_repetition(pan_number) = false
      and fn_check_sequence(substring(pan_number,1,5)) = false
      and fn_check_sequence(substring(pan_number,6,4)) = false
      and pan_number ~ '^[A-Z]{5}[0-9]{4}[A-Z]$'
)
select cln.pan_number,
       case when vld.pan_number is null 
            then 'Invalid PAN' 
            else 'Valid PAN' 
       end as status
from cte_cleaned_pan cln
left join cte_valid_pan vld on vld.pan_number = cln.pan_number;

-- Summary Report
with cte as (
    select 
        (select count(*) from stg_pan_numbers_dataset) as total_processed_records,
        count(*) filter (where vw.status = 'Valid PAN') as total_valid_pans,
        count(*) filter (where vw.status = 'Invalid PAN') as total_invalid_pans
    from vw_valid_invalid_pans vw
)
select total_processed_records, total_valid_pans, total_invalid_pans,
       total_processed_records - (total_valid_pans + total_invalid_pans) as missing_incomplete_pans
from cte;

-- 🔹 Function for Single Input Validation
create or replace function validate_pan(p_pan text)
returns text
language plpgsql
as $$
declare
    v_pan text := upper(trim(p_pan));
begin
    if v_pan is null or v_pan = '' then
        return 'Invalid PAN';
    elsif v_pan ~ '^[A-Z]{5}[0-9]{4}[A-Z]$'
          and fn_check_adjacent_repetition(v_pan) = false
          and fn_check_sequence(substring(v_pan,1,5)) = false
          and fn_check_sequence(substring(v_pan,6,4)) = false
    then
        return 'Valid PAN';
    else
        return 'Invalid PAN';
    end if;
end;
$$;

-- 🔹 Demo: Check a PAN number manually
select validate_pan('EBHPG5897M');  -- Replace with your input

