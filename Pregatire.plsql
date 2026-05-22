-- Cerință: Să se scrie un bloc anonim care extrage numele, prenumele și salariul angajatului cu ID-ul 100.  
-- Dacă salariul este mai mare de 20.000, să se afișeze un mesaj că este în topul executiv.  
-- Dacă salariul este între 10.000 și 20.000, să se calculeze și să se afișeze o primă de 10%.  
-- Pentru ceilalți, prima este de 5%. 
--  Obligatoriu: Tratați excepțiile în cazul în care angajatul nu există sau dacă interogarea returnează mai multe rânduri.

DECLARE
    v_ang ANGAJATI%ROWTYPE;
    v_id_ang ANGAJATI.ID_ANGAJAT%TYPE := 100;
BEGIN
    SELECT * INTO v_ang FROM ANGAJATI WHERE ID_ANGAJAT = v_id_angajat;
    
END;