-- Funkcia opraví "dvakrát zakódované" texty (napr. "MonzÃ³" -> "Monzó").
-- Ak oprava nejde (text nie je takto poškodený), vráti pôvodný text.
{% macro create_fix_encoding_function() %}
    create schema if not exists silver;
    create or replace function silver.fix_encoding(t text) returns text
    language plpgsql immutable as $$
    declare
        r text := t;
        i int;
    begin
        if r is null then return null; end if;
        -- vzory, kde sa pri poškodení stratil bajt 
        r := replace(r, 'Ã¢Â?Â?', '''');     -- typografický apostrof ’
        r := replace(r, 'Ã?Â', 'Ã');         -- napr. GÃ?Â¼nter -> GÃ¼nter -> Günter
        r := replace(r, 'Â?', ' ');           -- nezlomiteľná medzera
        for i in 1..2 loop                       -- niektoré texty sú poškodené 2x
            exit when r !~ '[ÃÂ]';
            begin
                r := convert_from(convert_to(r, 'WIN1252'), 'UTF8');
            exception when others then
                exit;
            end;
        end loop;
        return r;
    end;
    $$;
{% endmacro %}
