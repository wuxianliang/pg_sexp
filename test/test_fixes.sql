-- Regression checks for parser/output/cdr fixes; any failure raises.
\echo '=== FIX REGRESSION TESTS FOR pg_sexp ==='
DO $$
DECLARE
    s text;
BEGIN
    -- '1.0' must come back as a float equal to the original.
    IF sexp_typeof(('1.0'::sexp)::text::sexp) <> 'float' THEN
        RAISE EXCEPTION 'float 1.0 lost its type: %', ('1.0'::sexp)::text;
    END IF;
    IF ('1.0'::sexp)::text::sexp <> '1.0'::sexp THEN
        RAISE EXCEPTION 'float 1.0 did not round-trip';
    END IF;
    FOREACH s IN ARRAY ARRAY['100000000000000000000.0', '0.00000000000000000001', '-3.0',
                             '0.1', '123456789.125', '0.000000000000000000000000000000000000001']
    LOOP
        IF sexp_typeof((s::sexp)::text::sexp) <> 'float' OR (s::sexp)::text::sexp <> s::sexp THEN
            RAISE EXCEPTION 'float % did not round-trip: %', s, (s::sexp)::text;
        END IF;
    END LOOP;

    -- Integers outside int64 are rejected instead of clamped.
    BEGIN
        PERFORM '99999999999999999999'::sexp;
        RAISE EXCEPTION 'int64 overflow was accepted';
    EXCEPTION WHEN numeric_value_out_of_range THEN NULL;
    END;
    IF ('9223372036854775807'::sexp)::text <> '9223372036854775807' THEN
        RAISE EXCEPTION 'int64 max did not round-trip';
    END IF;

    -- cdr of a large list hashes like the equal literal.
    IF sexp_hash(cdr('(a b c d e f g)'::sexp)) <> sexp_hash('(b c d e f g)'::sexp) THEN
        RAISE EXCEPTION 'cdr hash differs from literal hash';
    END IF;
    IF sexp_hash(cdr('(a 1 "s" 2.5 (x y) z w)'::sexp)) <> sexp_hash('(1 "s" 2.5 (x y) z w)'::sexp) THEN
        RAISE EXCEPTION 'cdr hash differs from literal hash (mixed)';
    END IF;

END $$;
\echo '=== ALL FIX TESTS PASSED ==='
