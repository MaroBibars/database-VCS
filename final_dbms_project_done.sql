create database VCS;
use VCS;
create table Volunteers (
VolunteerID int primary key not null ,
FirstName varchar(50) not null,
LastName varchar(50) not null,
Email varchar(100) not null unique,
Phone varchar(20) not null,
City varchar(20) not null,
State varchar(20),
StreetName varchar(50),
DateOfBirth date not null,
JoinDate date not null,
Status ENUM ('Active', 'Inactive') not null default 'Active'
);
select * from volunteers;

create table Contacts(
ContactID int primary key not null,
VolunteerID int not null,
ContactFirstName varchar(20) not null,
ContactLastName varchar(20) not null,
Relationship varchar(20) not null,
ContactPhone varchar(20) not null,
ContactEmail varchar(100) not null unique,
constraint fk_contacts_volunteer FOREIGN KEY (VolunteerID) references Volunteers (VolunteerID) on delete cascade 
);

create table Skills (
SkillId int auto_increment primary key not null,
SkillName varchar(50) not null unique,
Description text
);

create table VolunteerSkills (
VolunteerID int not null,
SkillID int not null,
ProficiencyLevel ENUM('Beginner','Intermediate','Advanced' ,'Expert') default 'Beginner',
constraint fk_vs_volunteer foreign key (VolunteerID) references Volunteers (VolunteerID) on delete cascade on update cascade,
constraint fk_vs_skills foreign key (SkillID) references Skills (SkillID) on delete cascade on update cascade
);

create table Availability (
VolunteerID int not null,
AvailableDate date not null,
StartTime time not null,
EndTime time not null,
primary key (VolunteerID,AvailableDate,StartTime,EndTime),
constraint fk_availability_volunteer foreign key (VolunteerID) references Volunteers (VolunteerID) on delete cascade on update cascade
);

create table Events (
EventID int auto_increment primary key not null,
EventName varchar(200) not null,
EventDate date not null,
VolunteerID int not null,
Location varchar(200) not null,
Description text,
OrganizerFirstName varchar(50) not null,
OrganizerLastName varchar (50) not null,
StartTime time not null,
EndTime time not null,
constraint fk_events_volunteer foreign key (VolunteerID) references Volunteers (VolunteerID) on delete cascade on update cascade
);

create table Tasks (
TaskID int primary key not null,
TaskName varchar(100) not null,
Description text,
SkillID int not null,
EstimatedDuration int not null,
constraint fk_tasks_skills foreign key (SkillID) references Skills (SkillID) on delete cascade on update cascade
);

create table EventTasks (
EventTaskID int auto_increment primary key,
EventID int not null,
TaskID int not null,
TaskStartTime datetime not null,
TaskEndTime datetime not null,
foreign key (EventID) references Events(EventID) on delete cascade,
foreign key (TaskID) references Tasks(TaskID) on delete cascade,
CreatedAt timestamp default current_timestamp,
UpdatedAt timestamp default current_timestamp on update current_timestamp,
constraint chk_valid_datetime check (TaskStartTime < TaskEndTime)
);

create table Assignemnts (
AssignmentID int auto_increment primary key,
VolunteerID int not null,
EventTaskID int not null,
AssignmentDate date not null,
Status enum ('Assigned','completed','cancelled') not null default 'assigned',
foreign key (VolunteerID) references Volunteers(VolunteerID) on delete cascade,
foreign key (EventTaskID) references EventTasks(EventTaskID) on delete cascade,
CreatedAt timestamp default current_timestamp,
UpdatedAt timestamp default current_timestamp on update current_timestamp
);

create table logs (
LogID int auto_increment primary key,
VolunteerID int,
EventID int,
TaskID int,
ActionType enum('Created', 'Updated', 'Assigned', 'Completed', 'Cancelled', 'Deleted') not null,
ActionDate timestamp default current_timestamp,
Description text,
foreign key (VolunteerID) references Volunteers(VolunteerID) on delete set null,
foreign key (EventID) references Events(EventID) on delete set null,
foreign key (TaskID) references Tasks(TaskID) on delete set null
);

create table Alerts (
AlertID int auto_increment primary key,
VolunteerID int,
EventID int,
AlertType varchar(50) not null,
Message text not null,
CreatedDate timestamp default current_timestamp,
Status enum ('Unread', 'Read') not null default 'Unread',
foreign key (VolunteerID) references Volunteers(VolunteerID) on delete cascade,
FOREIGN KEY (EventID) references Events(EventID) on delete cascade
);

create table History (
HistoryID int auto_increment primary key,
VolunteerID int,
EventID int,
TaskID int,
ChangeType varchar(50) not null,
ChangeDate timestamp default current_timestamp,
OldValue text,
NewValue text,
foreign key (VolunteerID) references Volunteers(VolunteerID) on delete set null,
foreign key (EventID) REFERENCES Events(EventID) on delete set null,
foreign key (TaskID) references Tasks(TaskID) on delete set null
);

create table Feedback (
FeedbackID int auto_increment primary key,
VolunteerID int not null,
EventID int not null,
Rating int check (Rating between 1 and 5),
Comment text,
FeedbackDate timestamp default current_timestamp,
foreign key (VolunteerID) references Volunteers(VolunteerID) on delete cascade,
foreign key (EventID) references Events(EventID) on delete cascade 
);

create table Reports (
ReportID int auto_increment primary key,
ReportName varchar(200) not null,
ReportType enum ('Event Summary', 'Task Stats', 'Volunteer Hours', 'Skill Inventory', 'Feedback Summary') not null,
GeneratedDate timestamp default current_timestamp,
GeneratedBy varchar(100) not null,
FileLocation varchar(500)
);

create index idx_volunteer_email ON Volunteers(Email);
create index idx_volunteer_status ON Volunteers(Status);
create index idx_contacts_volunteer ON Contacts(VolunteerID);
create index idx_volunteerskills_volunteer ON VolunteerSkills(VolunteerID);
create index idx_volunteerskills_skill ON VolunteerSkills(SkillID);
create index idx_availability_volunteer_date ON Availability(VolunteerID, AvailableDate);
create index idx_events_date ON Events(EventDate);
create index idx_eventtasks_event ON EventTasks(EventID);
create index idx_eventtasks_task ON EventTasks(TaskID);
create index idx_assignments_volunteer ON Assignments(VolunteerID);
create index idx_assignments_eventtask ON Assignments(EventTaskID);
create index idx_logs_action_date ON Logs(ActionDate);
create index idx_alerts_status_date ON Alerts(Status, CreatedDate);
create index idx_feedback_event_volunteer ON Feedback(EventID, VolunteerID);
create index idx_reports_type_date ON Reports(ReportType, GeneratedDate);