create table Nurse
(
    id         varchar(10)  null comment 'primary key and foreign key to employee''s table'
        primary key,
    speciality varchar(150) null comment 'medical speciality',
    constraint Nurse_employee_id_fk
        foreign key (id) references employee (id)
            on update cascade on delete cascade
);

alter table employee
    change spec speciality varchar(150) default 'not medical' null comment 'employee (medical)specialty';

alter table nurse
    add starting_location binary(16) not null comment 'nurse''s home or starting location in general';

alter table nurse
    add constraint nurse_locations_id_fk
        foreign key (starting_location) references locations (id)
            on update cascade;