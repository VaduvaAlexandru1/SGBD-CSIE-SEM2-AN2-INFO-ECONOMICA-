-- B.

-- CERINTA : Sa se realizeze un bloc PL/SQL care actualizeaza dinamic pretul unui zbor 
-- folosind EXECUTE IMMEDIATE. Utilizatorul va introduce ID-ul zborului, 
-- iar pretul acestuia va fi marit cu 20%.

DECLARE
    v_procent_scumpire NUMBER := 1.20;
    v_id_zbor NUMBER := '&id_zbor';
    v_sql VARCHAR2(200);
BEGIN
    v_sql := 'UPDATE flights SET base_price = base_price * :procent WHERE id = :id_z';
    EXECUTE IMMEDIATE v_sql
    USING v_procent_scumpire , v_id_zbor;
    DBMS_OUTPUT.PUT_LINE('Pretul zborului a fost actualizat');
    DBMS_OUTPUT.PUT_LINE(user);

    COMMIT;
END;

-- CERINTA : Sa se afiseze categoria unui zbor in functie de pretul acestuia folosind instructiunea CASE.

DECLARE 
    v_price flights.base_price%TYPE;
    v_tip VARCHAR2(20);
BEGIN
    SELECT base_price 
    INTO v_price 
    FROM flights 
    WHERE id = '&id_zbor';

    v_tip := 
        CASE 
            WHEN v_price < 160 THEN 'ECOONOMIC'
            WHEN v_price BETWEEN 160 AND 190 THEN 'STANDARD'
            ELSE 'PREMIUM'
        END;
    DBMS_OUTPUT.PUT_LINE('Categoria zborului: '||v_tip);
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- C.

-- CERINTA : Sa se determine tipul unui zbor in functie de pretul acestuia folosind structura IF.

DECLARE
    v_price flights.base_price%TYPE := &pret;
BEGIN
    IF v_price < 160 THEN
        DBMS_OUTPUT.PUT_LINE('Zbor economic');
    ELSIF v_price BETWEEN 160 AND 190 THEN
        DBMS_OUTPUT.PUT_LINE('Zbor standard');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Zbor premium');
    END IF;
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Sa se afiseze toate zborurile existente in baza de date impreuna cu preturile acestora folosind o structura repetitiva.

BEGIN 
    FOR r IN (SELECT flight_number , base_price FROM flights) LOOP
        DBMS_OUTPUT.PUT_LINE(r.flight_number || '->' || r.base_price || ' EUR');
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Sa se confirme automat toate rezervarile aflate in starea PENDING folosind o structura repetitiva si un cursor explicit.

DECLARE 
    CURSOR c_pending IS
        SELECT id 
        FROM BOOKINGS
        WHERE STATUS = 'PENDING';
    v_booking_id bookings.id%TYPE;
BEGIN
    OPEN c_pending;
    LOOP
        FETCH c_pending INTO v_booking_id;
        EXIT WHEN c_pending%NOTFOUND;

        UPDATE bookings
        SET status = 'CONFIRMED'
        WHERE id = v_booking_id;

        DBMS_OUTPUT.PUT_LINE('Booking confirmat : '|| v_booking_id);
        DBMS_OUTPUT.PUT_LINE(user);
    END LOOP;
END;

-- D.

-- CERINTA : Sa se memoreze in colectii de tip INDEX BY TABLE username-urile utilizatorilor si rolurile acestora (ADMIN sau CLIENT).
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
    FOR j IN 1..v_usernames.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(v_usernames(j) || ' - ' || v_roles(j));
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(user);

END;

-- CERINTA : Sa se modeleze ruta unui zbor cu escala utilizand o colectie de tip VARRAY.

DECLARE 
    TYPE t_route IS VARRAY(5)
    OF airports.code%TYPE;

    v_route t_route := t_route(
        'OTP',
        'VIE',
        'CDG',
        'LHR'
    );

BEGIN
    FOR i IN 1..v_route.COUNT LOOP
        IF i < v_route.COUNT THEN
            DBMS_OUTPUT.PUT_LINE(v_route(i)|| ' -> ');
        ELSE
            DBMS_OUTPUT.PUT_LINE(v_route(i));
        END IF;

    END LOOP;
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- Să se realizeze un bloc PL/SQL care colectează toate rezervările unui utilizator specificat de la tastatură, 
-- folosind o colecție de tip nested table și instrucțiunea BULK COLLECT. Pentru fiecare rezervare se vor afișa 
-- informații despre zbor (număr zbor, status rezervare și preț). Dacă utilizatorul nu are rezervări, se va afișa un mesaj 
-- corespunzător.

DECLARE
    TYPE t_flights_info IS TABLE OF VARCHAR2(200);
    v_flights t_flights_info := t_flights_info();
    v_user_id users.id%TYPE := &user_id;
BEGIN
    SELECT
        f.flight_number || ' -> ' ||
        b.status || ' -> ' ||
        f.base_price || ' $'
    BULK COLLECT INTO v_flights
    FROM bookings b
    JOIN flights f
    ON b.flight_id = f.id
    WHERE b.user_id = v_user_id;

    IF v_flights.COUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Utilizatorul nu are rezervari');
    ELSE

        FOR i IN 1..v_flights.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(v_flights(i));
        END LOOP;
    END IF;
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- E.

-- CERINTA : Sa se afiseze username-ul unui utilizator pe baza ID-ului introdus. In cazul in care utilizatorul nu exista, se va trata exceptia NO_DATA_FOUND.
DECLARE
    v_username users.username%TYPE;
BEGIN

    SELECT username
    INTO v_username
    FROM users
    WHERE id = &user_id;

    DBMS_OUTPUT.PUT_LINE('User: ' || v_username);
    DBMS_OUTPUT.PUT_LINE(user);


EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Utilizatorul nu exista');

END;

-- Să se încerce obținerea unui singur user, dar interogarea returnează mai mulți. Tratarea exceptiei TOO_MANY_ROWS

DECLARE 
    v_username users.username%TYPE;
BEGIN
    SELECT username 
    INTO v_username 
    FROM users
    WHERE is_admin = 0;
    DBMS_OUTPUT.PUT_LINE(v_username);
    DBMS_OUTPUT.PUT_LINE(user);

EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Interogarea a returnat mai multe randuri');
END;

-- CERINTA : Să se realizeze un bloc PL/SQL în care utilizatorul introduce prețul unui zbor de la tastatură. 
-- Programul trebuie să încerce conversia valorii introduse la tip numeric și 
-- să afișeze un mesaj de eroare dacă utilizatorul introduce o valoare invalidă (ex: litere sau simboluri în loc de număr).

DECLARE
    v_price NUMBER;
BEGIN 
    v_price := TO_NUMBER('&pret');
    DBMS_OUTPUT.PUT_LINE('Pret introdus corect ' || v_price);
    DBMS_OUTPUT.PUT_LINE(user);

EXCEPTION
    WHEN VALUE_ERROR THEN
        DBMS_OUTPUT.PUT_LINE('Eroare: valoare invalida introdusa (nu este numar)');
END;

-- CERINTA  : Dacă o rezervare este CANCELLED, se ridică o excepție.

DECLARE 
    e_booking_cancelled EXCEPTION;
    v_status bookings.status%TYPE;
BEGIN
    SELECT status 
    INTO v_status
    FROM bookings
    WHERE id = '&booking_id';
    
    IF v_status = 'CANCELLED' THEN 
        RAISE e_booking_cancelled;
    END IF;
    DBMS_OUTPUT.PUT_LINE('Booking valid');
    DBMS_OUTPUT.PUT_LINE(user);

EXCEPTION
    WHEN e_booking_cancelled THEN
        DBMS_OUTPUT.PUT_LINE('Rezervarea este anulata');

END;

-- CERINTA : Dacă nu există bilet pentru o rezervare, se ridică excepție personalizată.

DECLARE
    e_no_ticket EXCEPTION;
    v_ticket tickets.ticket_number%TYPE;
BEGIN
    SELECT ticket_number
    INTO v_ticket
    FROM tickets
    WHERE booking_id = '&booking_id';

    DBMS_OUTPUT.PUT_LINE('Ticket: ' || v_ticket);
    DBMS_OUTPUT.PUT_LINE(user);

EXCEPTION
    WHEN NO_DATA_FOUND THEN 
        RAISE e_no_ticket;
    
    WHEN e_no_ticket THEN 
        DBMS_OUTPUT.PUT_LINE('Nu exista bilet pentru aceasta rezervare');
END;

-- F.

-- CERINTA : Să se actualizeze statusul rezervărilor din PENDING în CONFIRMED și să se afișeze câte rânduri au fost afectate.
BEGIN 
    UPDATE bookings
    SET status = 'CONFIRMED'
    WHERE status = 'PENDING';
    DBMS_OUTPUT.PUT_LINE('Rezervari actualizate: ' || SQL%ROWCOUNT);
    DBMS_OUTPUT.PUT_LINE(user);

END;

-- CERINTA : Să se afișeze toți utilizatorii din baza de date folosind un cursor explicit .
DECLARE
    CURSOR c_users IS
        SELECT username , first_name , last_name 
        FROM users;
    v_username users.username%TYPE;
    v_first users.first_name%TYPE;
    v_last users.last_name%TYPE;
BEGIN
    OPEN c_users;
    LOOP
        FETCH c_users INTO v_username , v_first , v_last;
        EXIT WHEN c_users%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_username || '-' || v_first || '-' || v_last);
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Să se afișeze toate rezervările unui utilizator specificat de la tastatură.

DECLARE
    CURSOR c_bookings(p_user_id NUMBER) IS
        SELECT b.id, f.flight_number, b.status
        FROM bookings b
        JOIN flights f ON b.flight_id = f.id
        WHERE b.user_id = p_user_id;
BEGIN
    FOR r IN c_bookings(&user_id) LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Booking ID: ' || r.id ||
            ' | Flight: ' || r.flight_number ||
            ' | Status: ' || r.status
        );
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Să se anuleze o rezervare folosind o procedura.
CREATE OR REPLACE PROCEDURE cancel_booking(p_booking_id NUMBER) IS
    BEGIN
        UPDATE bookings
        SET status = 'CANCELLED'
        WHERE id = p_booking_id;
    END;

BEGIN
    cancel_booking(2);
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Să se confirme o rezervare folosind o procedura.
CREATE OR REPLACE PROCEDURE confirm_booking(p_booking_id NUMBER) IS
    BEGIN
        UPDATE bookings
        SET status = 'CONFIRMED'
        WHERE id = p_booking_id;
    END;

BEGIN
    confirm_booking(1);
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Să se genereze un bilet pentru o rezervare folosind o procedura.

CREATE OR REPLACE PROCEDURE generate_ticket(
    p_booking_id NUMBER,
    p_seat_number VARCHAR2
) IS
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
    END;

BEGIN 
    generate_ticket(2 , 22);
    DBMS_OUTPUT.PUT_LINE(user);
END;


-- CERINTA : Să se creeze o functie care returneaza numărul total de utilizatori.
CREATE OR REPLACE FUNCTION get_user_count
RETURN NUMBER
IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM users;

        RETURN v_count;
    END;

BEGIN
    DBMS_OUTPUT.PUT_LINE(get_user_count());
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Să se creeze o functie care calculeaza prețul mediu al zborurilor.

CREATE OR REPLACE FUNCTION get_avg_flight_price
RETURN NUMBER IS
        v_avg NUMBER;
    BEGIN
        SELECT AVG(base_price)
        INTO v_avg
        FROM flights;

        RETURN v_avg;
    END;

BEGIN
    DBMS_OUTPUT.PUT_LINE(get_avg_flight_price());
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Să se creeze o functie care returneaza numărul de rezervări ale unui utilizator.
CREATE OR REPLACE FUNCTION get_user_bookings(p_user_id NUMBER)
RETURN NUMBER IS
        v_count NUMBER;
    BEGIN 
        SELECT COUNT(*) 
        INTO v_count 
        FROM bookings
        WHERE user_id = p_user_id;

        RETURN v_count;
    END;

BEGIN
    DBMS_OUTPUT.PUT_LINE(get_user_bookings(2));
    DBMS_OUTPUT.PUT_LINE(user);
END;

-- CERINTA : Să se creeze un pachet care grupează funcții și proceduri legate de gestionarea rezervărilor.

CREATE OR REPLACE PACKAGE booking_pkg AS
    FUNCTION get_user_bookings(p_user_id NUMBER)
    RETURN NUMBER;

    PROCEDURE cancel_booking(p_booking_id NUMBER);
    PROCEDURE confirm_booking(p_booking_id NUMBER);
END;

CREATE OR REPLACE PACKAGE BODY booking_pkg AS
    FUNCTION get_user_bookings(p_user_id NUMBER)
    RETURN NUMBER IS
            v_count NUMBER;
        BEGIN 
            SELECT COUNT(*)
            INTO v_count
            FROM bookings 
            WHERE user_id = p_user_id;

            RETURN v_count;
        END;

    PROCEDURE cancel_booking(p_booking_id NUMBER) IS
        BEGIN
            UPDATE bookings
            SET status = 'CANCELLED'
            WHERE id =  p_booking_id;
        END;

    PROCEDURE confirm_booking(p_booking_id NUMBER) IS
        BEGIN
            UPDATE bookings
            SET status = 'CONFIRMED'
            WHERE id = p_booking_id;
        END;
END;

-- H.

-- CERINTA : Să se afișeze un mesaj când se inserează o rezervare nouă.

CREATE OR REPLACE TRIGGER trg_booking_insert
AFTER INSERT ON bookings
    BEGIN
        DBMS_OUTPUT.PUT_LINE('A fost adaugata o rezervare noua');
    END;

-- CERINTA : Să se afișeze un mesaj când se șterge o rezervare.

CREATE OR REPLACE TRIGGER trg_booking_delete
AFTER DELETE ON bookings
    BEGIN
        DBMS_OUTPUT.PUT_LINE('O rezervare a fost stearsa');
    END;

-- CERINTA : Să nu se permită modificarea unei rezervări dacă este CANCELLED.

CREATE OR REPLACE TRIGGER trg_booking_update
BEFORE UPDATE ON bookings
FOR EACH ROW
    BEGIN
        IF :OLD.status = 'CANCELLED' THEN 
            RAISE_APPLICATION_ERROR(-20001,'Nu se poate modifica o rezervare anulata');
        END IF;
    END;

-- CERINTA : Dacă nu se introduce locul (seat), să fie setat automat.

CREATE OR REPLACE TRIGGER trg_ticket_seat
BEFORE INSERT ON tickets
FOR EACH ROW
    BEGIN
        IF :NEW.seat_number IS NULL THEN 
            :NEW.seat_number := 'AUTO';
        END IF;
    END;
