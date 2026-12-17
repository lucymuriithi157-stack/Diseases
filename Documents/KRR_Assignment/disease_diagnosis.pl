
% ==========================================
% KRR ASSIGNMENT 2
% PROLOG DISEASE DIAGNOSIS SYSTEM
% ==========================================

% 1. FACTS: Diseases and their symptoms

disease_symptoms(flu,
    [fever, cough, headache, muscle_aches, fatigue]).

disease_symptoms(common_cold,
    [sneezing, runny_nose, sore_throat, cough, nasal_congestion]).

disease_symptoms(malaria,
    [fever, chills, headache, fatigue, muscle_aches]).


% 2. LIST OF SYMPTOMS TO ASK THE PATIENT

all_symptoms([
    fever,
    cough,
    headache,
    muscle_aches,
    fatigue,
    sneezing,
    runny_nose,
    sore_throat,
    nasal_congestion,
    chills
]).


% 3. INTERACTIVE SYMPTOM COLLECTION

collect_symptoms([], []).

collect_symptoms([Symptom|Rest], Present) :-
    format('Do you have ~w? (yes/no): ', [Symptom]),
    read(Answer),
    collect_symptoms(Rest, Remaining),
    (
        Answer == yes ->
        Present = [Symptom|Remaining]
        ;
        Present = Remaining
    ).


% 4. RECURSIVE CHECK: ALL SYMPTOMS

subset_list([], _).

subset_list([Symptom|Rest], PatientSymptoms) :-
    member(Symptom, PatientSymptoms),
    subset_list(Rest, PatientSymptoms).


all_symptoms_diagnosis(Disease, PatientSymptoms) :-
    disease_symptoms(Disease, RequiredSymptoms),
    subset_list(RequiredSymptoms, PatientSymptoms).


% 5. COUNT MATCHING SYMPTOMS RECURSIVELY

count_matches([], _, 0).

count_matches([Symptom|Rest], PatientSymptoms, Count) :-
    count_matches(Rest, PatientSymptoms, Remaining),
    (
        member(Symptom, PatientSymptoms) ->
        Count is Remaining + 1
        ;
        Count = Remaining
    ).


% 6. ENOUGH-SYMPTOMS APPROACH

threshold_diagnosis(Disease, PatientSymptoms,
                    Matches, Total, Confidence) :-

    disease_symptoms(Disease, Symptoms),
    count_matches(Symptoms, PatientSymptoms, Matches),
    length(Symptoms, Total),
    Matches >= 3,
    Confidence is round((Matches / Total) * 100).


% 7. EXPLANATION FACILITY

explain(Disease, PatientSymptoms) :-

    disease_symptoms(Disease, Symptoms),

    findall(Symptom,
        (member(Symptom, Symptoms),
         member(Symptom, PatientSymptoms)),
        Matched),

    format('Symptoms supporting diagnosis: ~w~n', [Matched]).


% 8. REPORT ALL-SYMPTOMS RESULTS

report_all([], _) :-
    writeln('No disease satisfied the all-symptoms approach.').

report_all([Disease|Rest], PatientSymptoms) :-
    format('Diagnosis: ~w~n', [Disease]),
    writeln('Confidence: 100%'),
    explain(Disease, PatientSymptoms),
    nl,
    report_all(Rest, PatientSymptoms).
   

% 9. REPORT THRESHOLD RESULTS

report_threshold([], _) :-
    writeln('No disease met the minimum symptom threshold.').

report_threshold(
    [result(Disease, Matches, Total, Confidence)|Rest],
    PatientSymptoms) :-

    format('Diagnosis: ~w~n', [Disease]),
    format('Matching symptoms: ~w/~w~n', [Matches, Total]),
    format('Confidence: ~w%~n', [Confidence]),
    explain(Disease, PatientSymptoms),
    nl,
    report_threshold(Rest, PatientSymptoms).


% 10. MAIN INTERACTIVE PROGRAM

start :-

    writeln('================================'),
    writeln('   DISEASE DIAGNOSIS SYSTEM'),
    writeln('================================'),

    writeln('Choose diagnosis approach:'),
    writeln('1. All symptoms approach'),
    writeln('2. Enough symptoms approach'),
    read(Choice),

    all_symptoms(Symptoms),

    writeln('Answer the following questions.'),
    collect_symptoms(Symptoms, PatientSymptoms),

    nl,

    (
        Choice == 1 ->

        findall(Disease,
            all_symptoms_diagnosis(Disease, PatientSymptoms),
            Results),

        writeln('ALL-SYMPTOMS DIAGNOSIS RESULTS:'),
        report_all(Results, PatientSymptoms)

        ;

        Choice == 2 ->

        findall(result(Disease, Matches, Total, Confidence),
            threshold_diagnosis(
                Disease, PatientSymptoms,
                Matches, Total, Confidence),
            Results),

        writeln('ENOUGH-SYMPTOMS DIAGNOSIS RESULTS:'),
        report_threshold(Results, PatientSymptoms)

        ;

        writeln('Invalid choice. Please select 1 or 2.')
    ).
