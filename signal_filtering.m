% ========================================================================
% COMPLETE FILTERING OF THE SIGNAL 
% ========================================================================
load('EMG_Data_XSens_Iso_Exc_COD_anonyme.mat','EMG_Data');
EMG_Data_Filtered = EMG_Data;
%Define the parameters : 
Fs = 2100; 
F_highb = 30;
F_lowb = 400;
F_low = 5;
window_size = round(0.250*Fs); 
subject_names = fieldnames(EMG_Data); %Name of each subject
mvic_trials = {'Isokinetics_droit', 'Isokinetics_gauche'};
left_muscles = {'left_VM', 'left_VL', 'left_RF', 'left_BF', 'left_ST'};
right_muscles = {'right_VM', 'right_VL', 'right_RF', 'right_BF', 'right_ST'};
COD_Trials = {'COD_droit_UN', 'COD_gauche_UN', 'COD_droit_PP', 'COD_gauche_PP'};

%MVIC COMPUTATION
for s = 1:length(subject_names)
    subject = subject_names{s};

    for m = 1:length(mvic_trials)
        trial = mvic_trials{m};

        if isfield(EMG_Data.(subject)(1), trial)
            muscle_names = fieldnames(EMG_Data.(subject)(1).(trial));
            
            for j = 2:length(muscle_names)
                muscle = muscle_names{j};

                if isfield(EMG_Data.(subject)(1).(trial).(muscle), 'raw')
                    signal_env = get_signal_filtered(EMG_Data.(subject)(1).(trial).(muscle).raw.data, Fs, F_highb, F_lowb, F_low);
                    signal_movmean = movmean(signal_env, window_size);
                    true_mvic = max(signal_movmean);

                    EMG_Data_Filtered.(subject)(1).(trial).(muscle).envelope = signal_env;
                    EMG_Data_Filtered.(subject)(1).(trial).(muscle).IMVC_Value = true_mvic;
                end
            end
        end
    end
end

%CREATION OF THE SIGNAL ENVELOPE (COD)

for s = 1:length(subject_names)
    subject = subject_names{s};

    for c = 1:length(COD_Trials)
        cod = COD_Trials{c};
        
        for m = 2:length(muscle_names)
            muscle = muscle_names{m};

            if isfield(EMG_Data_Filtered.(subject)(1).(cod).(muscle), 'raw')
                EMG_Data_Filtered.(subject)(1).(cod).(muscle).envelope = get_signal_filtered(EMG_Data.(subject)(1).(cod).(muscle).raw.data, Fs, F_highb, F_lowb, F_low);
            end
        end
    end
end

%MVIC NORMALIZATION, TIME NORMALIZATION & MUSCLE ACTIVATION

for s = 1:length(subject_names)
    subject = subject_names{s};

    for c = 1:length(COD_Trials)
        cod = COD_Trials{c};
        muscle_names = fieldnames(EMG_Data_Filtered.(subject)(1).(cod));
        %index for time normalization 
        idx_start = EMG_Data_Filtered.(subject)(1).(cod).Info.time_1_cycle;
        idx_impact = EMG_Data_Filtered.(subject)(1).(cod).Info.time_2_impact;
        idx_stop = EMG_Data_Filtered.(subject)(1).(cod).Info.time_3_cycle;

        for i = 2:length(muscle_names)
            muscle = muscle_names{i};

            if ismember(muscle,left_muscles)
                trial = mvic_trials{2};
            else
                trial = mvic_trials{1};
            end
            
            muscle_mvic = EMG_Data_Filtered.(subject)(1).(trial).(muscle).IMVC_Value;
            normalized_env = (EMG_Data_Filtered.(subject)(1).(cod).(muscle).envelope / muscle_mvic) * 100;
            EMG_Data_Filtered.(subject)(1).(cod).(muscle).normalized_envelope = normalized_env;

            %Muscle Activation 
            [acti_binary, on_idxs, off_idxs] = get_muscle_activation(normalized_env, Fs, 15);
            EMG_Data_Filtered.(subject)(1).(cod).(muscle).on_idxs = on_idxs;
            EMG_Data_Filtered.(subject)(1).(cod).(muscle).off_idxs = off_idxs;
            EMG_Data_Filtered.(subject)(1).(cod).(muscle).activation_binary = acti_binary;
            %Time normalization
            EMG_Data_Filtered.(subject)(1).(cod).(muscle).time_normalized_envelope = time_normalization(normalized_env, idx_start, idx_stop, idx_impact);

        end
    end
end

save('EMG_Data_Filtered','EMG_Data_Filtered');