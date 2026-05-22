CREATE TABLE tickets (
    id NUMBER PRIMARY KEY,
    booking_id NUMBER UNIQUE NOT NULL,
    ticket_number NUMBER UNIQUE NOT NULL,
    seat_number VARCHAR2(5),
    issued_date DATE DEFAULT SYSDATE,

    CONSTRAINT fk_ticket_booking
    FOREIGN KEY (booking_id)
    REFERENCES bookings(id)
);

CREATE SEQUENCE seq_ticket_id
START WITH 1
INCREMENT BY 1;


CREATE SEQUENCE seq_ticket_number
START WITH 10000
INCREMENT BY 1;

-- B. 
-- LDD
-- Se creaza o tabela de log-uri 
BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE log_activitate (
        id_log NUMBER GENERATED ALWAYS AS IDENTITY,
        mesaj VARCHAR2(200),
        data_actiune DATE DEFAULT SYSDATE
    )';
    DBMS_OUTPUT.PUT_LINE('Tabela log_activitate a fost creata');
END;
/

-- Adaugarea unei coloane noi intr-o tabela existenta
DECLARE
    v_nume_coloana VARCHAR2(30) := '&coloana';
    v_tip_date     VARCHAR2(30) := '&tip_data';
    v_nume_tabela  VARCHAR2(30) := '&nume_tabela';
BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE ' || v_nume_tabela || ' ADD ' || v_nume_coloana || ' ' || v_tip_date;
    
    DBMS_OUTPUT.PUT_LINE('Tabela ' || v_nume_tabela || ' a fost actualizata cu coloana: ' || v_nume_coloana);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Eroare: S-a produs o eroare la modificarea tabelei. Verificati numele si tipul de date.');
END;
/

--LMD
-- Sa se stearga o rezervare pe baza unui ID primit de la tastatura
DECLARE
    v_id_rezervare NUMBER := '&id'; 
    v_sql VARCHAR2(100);
BEGIN
    v_sql := 'DELETE FROM bookings WHERE id = :cod';
    EXECUTE IMMEDIATE v_sql USING v_id_rezervare;
    
    IF SQL%ROWCOUNT > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Rezervarea a fost stearsa cu succes.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Nu s-a gasit nicio rezervare cu acest ID.');
    END IF;
END;
/

-- Sa se actualizeze pretul unui zbor cu id-ul primit de la utilizator
DECLARE
    v_procent_scumpire NUMBER := 1.20; 
    v_id_zbor NUMBER := '&id_zbor';
    v_sql VARCHAR2(200);
BEGIN
    v_sql := 'UPDATE flights SET base_price = base_price * :procent WHERE id = :id_z';
    
    EXECUTE IMMEDIATE v_sql USING v_procent_scumpire, v_id_zbor;
    
    DBMS_OUTPUT.PUT_LINE('Pretul zborului ' || v_id_zbor || ' s-a actualizat');
    COMMIT;
END;
/

-- C IF/CASE LOOP/FOR/WHILE

-- IF -> Clasificati zborurile dupa pret folosind if: 
DECLARE
    v_price flights.base_price%TYPE := &pret;
BEGIN
    IF v_price < 160 THEN
        DBMS_OUTPUT.PUT_LINE('Zbor de lachei');
    ELSIF v_price BETWEEN 160 AND 190 THEN
        DBMS_OUTPUT.PUT_LINE('Zbor de mij');
    ELSE 
        DBMS_OUTPUT.PUT_LINE('Zbor de lachei cu bani');
    END IF;
END;

-- CASE -> 
DECLARE
    v_price flights.base_price%TYPE;
    v_type VARCHAR2(20);
BEGIN
    SELECT base_price INTO v_price
    FROM FLIGHTS WHERE id = &id_zbor;

    v_type :=
        CASE
            WHEN v_price < 160 THEN
                'ECONOMIC'
            WHEN v_price BETWEEN 160 AND 190 THEN
                'STANDARD'
            ELSE 
                'PREMIUM'
        END;
    DBMS_OUTPUT.PUT_LINE('Zborul este : ' || v_type);
END;


-- FOR LOOP -> Sa se afiseze toate zborurile
BEGIN 
    FOR r IN (SELECT flight_number , base_price FROM FLIGHTS) LOOP
        DBMS_OUTPUT.PUT_LINE(r.flight_number || '-' || r.base_price || '$');
    END LOOP;
END;

-- WHILE LOOP -> sa se simuleze procesarea rezervarilor 

DECLARE 
    CURSOR c IS 
        SELECT id FROM BOOKINGS WHERE status = 'PENDING';
    v_id bookings%TYPE;
BEGIN 
    OPEN C;

    LOOP 
        FETCH c INTO v_id;
        EXIT WHEN c%NOTFOUND;

        UPDATE BOOKINGS
        SET status = 'CONFIRMED'
        WHERE id = v_id;

        DBMS_OUTPUT.PUT_LINE('Rezervarea' || v_id || 'a fost confirmata');
    END LOOP;

    CLOSE C;
END;

-- D. Colectii de date

-- INDEX BY TABLE -> Memorati colectii de tip INDEX BY TABLE informatiile depsre utilizatorii existenti in sistem , pentru fiecare utilizator se vor stoca username-ul si rolul 

DECLARE
    TYPE t_username IS TABLE OF users.username%TYPE
    INDEX BY PLS_INTEGER;

    TYPE t_role IS TABLE OF VARCHAR2(20)
    INDEX BY PLS_INTEGER;

    v_usernames t_username;
    v_roles t_role;

    i NUMBER := 0;
BEGIN
    FOR r IN (SELECT username, is_admin FROM users) LOOP

        i := i + 1;

        v_usernames(i) := r.username;

        v_roles(i) :=
            CASE
                WHEN r.is_admin = 1 THEN 'ADMIN'
                ELSE 'CLIENT'
            END;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Lista utilizatori:');

    FOR j IN 1..v_usernames.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(v_usernames(j) || ' - ' || v_roles(j));
    END LOOP;
END;
/

-- NESTED TABLE -> sa se realizeze un block PL/SQL care primeste ID-ul unui utilizator 
-- si colecteaza intr-o colectie de tip NESTED TABLE toate rezervarile acestuia.
-- se vor afisa numarul zborului , satusul rezervarii , pretul zborului

DECLARE
    TYPE t_flights_info IS TABLE OF VARCHAR2(200);
    v_flights t_flights_info;
    v_user_id users.id%TYPE := &user_id;
BEGIN
    SELECT f.flight_number || ' -> ' || b.status || ' -> ' || f.base_price || ' $'
    BULK COLLECT INTO v_flights FROM BOOKINGS b
    JOIN FLIGHTS f ON b.flight_id = f.id
    WHERE b.user_id = v_user_id;

    IF v_flights.COUNT = 0 THEN 
        DBMS_OUTPUT.PUT_LINE('Utilizatorul nu are rezervari');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Rezervarile utilizatorului : ');

        FOR i IN 1..v_flights.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(v_flights(i));
        END LOOP;
    END IF;
END;
/

-- VARRAY -> Sa se realizeze un bloc PL/SQL care modeleaza ruta unui zbor cu escala utilizand o colectie de tip VARRAY
-- Ruta va contine codurile aeroporturilor prin care trece zborul

DECLARE
    TYPE t_route IS VARRAY(5) OF airports.code%TYPE;

    v_route t_route := t_route();
BEGIN
    v_route.EXTEND(4);

    v_route(1) := 'OTP';
    v_route(2) := 'VIE';
    v_route(3) := 'CDG';
    v_route(4) := 'LHR';

    DBMS_OUTPUT.PUT_LINE('Ruta completa a zborului este : ');
    FOR i IN 1..v_route.COUNT LOOP
    
        IF i < v_route.COUNT THEN
            DBMS_OUTPUT.PUT(v_route(i) || ' -> ');
        ELSE
            DBMS_OUTPUT.PUT_LINE(v_route(i));
        END IF;

    END LOOP;
END;

CREATE OR REPLACE PROCEDURE generate_ticket(
    p_booking_id NUMBER,
    p_seat_number VARCHAR2
    )
IS
BEGIN
    INSERT INTO tickets(
        id,
        booking_id,
        ticket_number,
        seat_number
    )
    VALUES(
        seq_ticket_id.NEXTVAL,
        p_booking_id,
        seq_ticket_number.NEXTVAL,
        p_seat_number
    );
    DBMS_OUTPUT.PUT_LINE('Bilet generat cu succes');
END;

/