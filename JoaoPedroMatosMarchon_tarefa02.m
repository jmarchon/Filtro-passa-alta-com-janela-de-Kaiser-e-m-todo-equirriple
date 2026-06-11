clear;
clc;
close all;

% Especificacoes do filtro
Ap = 1;          %Ripple máximo na banda passante, medido em dB
Ar = 45;         %Atenuação mínima na banda de rejeição, medido em dB
Omega_r = 1050;  %Frequência de rejeição, medido em rad/s
Omega_p = 1200;  %Frequência de passagem, medido em rad/s
Omega_s = 6000;  %Frequência de amostragem, medido em rad/s

% Processo de amostragem, convertendo freq. analógica para digital
wr = 2*pi*Omega_r/Omega_s;
wp = 2*pi*Omega_p/Omega_s;
Dw = wp - wr;

% Equacoes de ondulaçao 
delta_p = (10^(0.05*Ap)-1)/(10^(0.05*Ap)+1);
delta_r = 10^(-0.05*Ar);
delta = min(delta_p,delta_r);

A = -20*log10(delta);
beta = 0.5842*(A-21)^0.4 + 0.07886*(A-21);

% Definindo a ordem do filtro
M = ceil((A-8)/(2.285*Dw));

% Mantendo ordem par:
if mod(M,2)~=0
    M = M + 1;
end
wc = (wp + wr)/2;

% Resposta ao impulso do passa-alta
n = 1:M/2;
h0 = 1 - wc/pi; % Amostra central
haux = -sin(wc*n)./(pi*n); % Demais amostras
hideal = [fliplr(haux) h0 haux]; % Sequência simétrica

% Aplicando janela de Kaiser (funcao pronta)
wk = kaiser(M+1,beta)';
h = hideal .* wk; % Multiplicacao ponto a ponto
[H,w] = freqz(h,1,2048); % Resposta em frequência

% Gerando o grafico
figure;
plot(w,20*log10(abs(H)),'LineWidth',1.5);
grid on;
xlabel('Frequência (rad)');
ylabel('Resposta de módulo (dB)');
title('Filtro FIR Passa-Altas - Janela de Kaiser');
xlim([0 pi]);

% Segunda etapa - Equiripple
% Frequências normalizadas
fr = wr/pi;
fp = wp/pi;
M = 104; % Ordem inicial
h = firpm(M,...
    [0 fr fp 1],...
    [0 0 1 1]);
[H,w] = freqz(h,1,2048); % Resposta em frequência
figure; % Gráfico
plot(w,20*log10(abs(H)),'LineWidth',1.5);
grid on;
xlabel('Frequência (rad)');
ylabel('Resposta de módulo (dB)');
title('Filtro FIR Passa-Altas - Método Equiripple');
xlim([0 pi]);