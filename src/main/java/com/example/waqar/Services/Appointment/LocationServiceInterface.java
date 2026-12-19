package com.example.waqar.Services.Appointment;

import com.example.waqar.Entities.Location;
import com.example.waqar.Entities.Nurse;

import java.time.LocalTime;
import java.util.Map;
import java.util.Set;

public interface LocationServiceInterface {

    Set<Nurse> getNursesByRadialDistance(int distance, LocalTime appointmentTime, Location location);

    Map<Nurse, Double> getTravelTimeOfEachNurse(Set<Nurse> nurses, LocalTime appointmentTime, Location location);
}
