% --- Housekeeping ---
clear, close, clc

% --- Arduino Connections ---
disp("Connecting to Bot Arduino...")
bot = arduino('COM4', 'Uno');
disp("Bot Arduino connected.")

disp("Connecting to Controller Arduino...")
controller = arduino('COM3', 'Uno', 'Libraries', 'Servo');
disp("Controller Arduino connected.")

% --- Pin Setup ---
% Servo + Button
servo1Pin = 'D3';
greenPin = 'D6';         % Servo button (claw toggle)

% Movement buttons
whitePin  = 'D2';        % Forward
redPin    = 'D13';       % Reverse
bluePin   = 'D4';        % Turn left
yellowPin = 'D5';        % Turn right

% Motor control pins on Bot Arduino
RtMotorDir = 'D7';
LtMotorDir = 'D8';
RtMotorSpd = 'D9';
LtMotorSpd = 'D10';

% --- Audio Files Setup ---
[openy, openFs] = audioread("OpeningClaw.mp3");
[closey, closeFs] = audioread("ClosingClaw.mp3");

% --- Servo Setup ---
s1 = servo(controller, servo1Pin);
writePosition(s1, 0.5);  % halfway

pause(1);

disp("Claw set to open.")

clawIsOpen = true;
prevGreen = 0;

% --- Motion Settings ---
speed = 0.5;

% --- MAIN LOOP ---
disp("Trash Trooper initialized and ready for use.")

while true
   % --- Read Button Inputs ---
   green = readDigitalPin(controller, greenPin);
   white = readDigitalPin(controller, whitePin);
   red   = readDigitalPin(controller, redPin);
   blue  = readDigitalPin(controller, bluePin);
   yellow = readDigitalPin(controller, yellowPin);

   % --- Claw Toggle ---
   if green == 1 && prevGreen == 0
       if clawIsOpen
           disp("Closing claw")
           sound(closey, closeFs); pause(0.5);
           writePosition(s1, 0);
           pause(1);
       else
           disp("Opening claw")
           sound(openy, openFs); pause(0.5);
           writePosition(s1, 0.5);
           pause(1);
       end

       currentPosition = readPosition(s1);
       disp("Servo Position: " + currentPosition)
       clawIsOpen = ~clawIsOpen;
   end
   prevGreen = green;

   % --- Bot Movement ---
   if white
       disp("FORWARD")
       writeDigitalPin(bot, RtMotorDir, 0);
       writeDigitalPin(bot, LtMotorDir, 0);
       writePWMDutyCycle(bot, RtMotorSpd, speed);
       writePWMDutyCycle(bot, LtMotorSpd, speed);

   elseif red
       disp("REVERSE")
       writeDigitalPin(bot, RtMotorDir, 1);
       writeDigitalPin(bot, LtMotorDir, 1);
       writePWMDutyCycle(bot, RtMotorSpd, speed);
       writePWMDutyCycle(bot, LtMotorSpd, speed);

   elseif blue
       disp("LEFT")
       writeDigitalPin(bot, RtMotorDir, 0);
       writeDigitalPin(bot, LtMotorDir, 1);
       writePWMDutyCycle(bot, RtMotorSpd, 0.4);
       writePWMDutyCycle(bot, LtMotorSpd, 0.4);

   elseif yellow
       disp("RIGHT")
       writeDigitalPin(bot, RtMotorDir, 1);
       writeDigitalPin(bot, LtMotorDir, 0);
       writePWMDutyCycle(bot, RtMotorSpd, 0.4);
       writePWMDutyCycle(bot, LtMotorSpd, 0.4);

   else
       % Stop motors if no movement button is pressed
       writePWMDutyCycle(bot, RtMotorSpd, 0);
       writePWMDutyCycle(bot, LtMotorSpd, 0);

   end
   pause(0.05);  % Reduce processor load by reducing amount of cycles
end