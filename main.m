% ========================================================================
% MAIN SCRIPT - VISUALIZATION  
% ========================================================================
clear; clc;

load('EMG_Data_Filtered.mat', 'EMG_Data_Filtered');
muscle_names = {"left_VM", "left_VL",  "left_RF", "left_BF", "left_ST", "right_VM", "right_VL", "right_RF", "right_BF", "right_ST"};
choice = menu('What type of graph do you wanna see ?', '1. Unanticipated vs Anticipated Muscle Contraction', '2. Co-contraction (Harmstring vs Quadriceps', '3. Symmetry (Left vs Right Leg Muscle Contraction)');

subject_names = fieldnames(EMG_Data_Filtered);
time_axis = -50:1:50;

switch choice
    case 1
        s = input("Which subject (S01,S02,S03,S05..,S11): ", 's');
        side = input("which side (gauche/droite): ", "s");
        if strcmp(side, 'gauche')
            for m = 1:length(muscle_names)
                plot_muscle_contraction_UN_PP(EMG_Data_Filtered.(s)(1).COD_gauche_UN.(muscle_names{m}).time_normalized_envelope,EMG_Data_Filtered.(s)(1).COD_gauche_PP.(muscle_names{m}).time_normalized_envelope,muscle_names{m});
            end
        else
            for m = 1:length(muscle_names)
                plot_muscle_contraction_UN_PP(EMG_Data_Filtered.(s)(1).COD_droit_UN.(muscle_names{m}).time_normalized_envelope,EMG_Data_Filtered.(s)(1).COD_droit_PP.(muscle_names{m}).time_normalized_envelope,muscle_names{m});
            end
        end
    case 2

end