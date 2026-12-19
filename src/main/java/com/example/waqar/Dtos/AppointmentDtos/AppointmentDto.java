package com.example.waqar.Dtos.AppointmentDtos;

import com.example.waqar.Dtos.PatientDtos.PatientDto;
import com.example.waqar.Dtos.ResponseBodyDto;
import com.example.waqar.Entities.AppointmentStatus;

import java.time.LocalDateTime;

public record AppointmentDto(PatientDto patient, String complaint, Boolean needsADoctor, Boolean wentToADoctor,
                             LocalDateTime dateTime, AppointmentStatus status, LocationDto location) implements ResponseBodyDto {

}
