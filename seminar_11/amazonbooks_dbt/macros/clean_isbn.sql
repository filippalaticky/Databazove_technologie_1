{% macro clean_isbn(col) %}
    case
        when length(regexp_replace(upper({{ col }}), '[^0-9X]', '', 'g')) = 13
             and regexp_replace(upper({{ col }}), '[^0-9X]', '', 'g') ~ '^97[89]'
            then regexp_replace(upper({{ col }}), '[^0-9X]', '', 'g')
        when length(regexp_replace(upper({{ col }}), '[^0-9X]', '', 'g')) >= 10
            then left(regexp_replace(upper({{ col }}), '[^0-9X]', '', 'g'), 10)
        else lpad(regexp_replace(upper({{ col }}), '[^0-9X]', '', 'g'), 10, '0')
    end
{% endmacro %}
