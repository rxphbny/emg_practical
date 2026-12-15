function [signal_env] = get_signal_filtered(raw_signal, Fs, F_highb, F_lowb, F_low)

raw_signal_centered = raw_signal - mean(raw_signal);

raw_signal_centered = hampel(raw_signal_centered, 50, 3);

[b_band, a_band] = butter(4, [F_highb, F_lowb]/(Fs/2), 'bandpass');
signal_band = filtfilt(b_band, a_band, raw_signal_centered);

signal_rect = abs(signal_band);

[b_low, a_low] = butter(2, F_low/(Fs/2), 'low');
signal_env = filtfilt(b_low, a_low, signal_rect);

