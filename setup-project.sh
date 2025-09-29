#!/bin/bash

# =================================================================
# TaskMaster API Project Scaffolding Script for VS Code
# =================================================================

echo "🚀 Starting TaskMaster API project setup..."

# --- 1. Root Directory Files and Folders ---
echo "    - Creating root files and directories..."

# Create the main source directory structure
mkdir -p src/main/java/com/example/taskmaster/controller
mkdir -p src/main/java/com/example/taskmaster/model
mkdir -p src/main/java/com/example/taskmaster/repository
mkdir -p src/main/java/com/example/taskmaster/service
mkdir -p src/main/resources/static
mkdir -p src/main/resources/templates
mkdir -p src/test/java/com/example/taskmaster

# Create placeholder for Kubernetes files
mkdir -p kubernetes

# --- 2. Create the pom.xml file ---
echo "    - Generating pom.xml..."
cat > pom.xml << EOL
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>2.7.5</version> <!-- You can update this version -->
        <relativePath/> <!-- lookup parent from repository -->
    </parent>
    <groupId>com.example</groupId>
    <artifactId>taskmaster-api</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>taskmaster-api</name>
    <description>TaskMaster To-Do List API</description>
    <properties>
        <java.version>11</java.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>com.mysql</groupId>
            <artifactId>mysql-connector-j</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
EOL

# --- 3. Create .gitignore file ---
echo "    - Generating .gitignore..."
cat > .gitignore << EOL
# Build artifacts
target/
*.jar
*.war
*.ear

# Log files
*.log

# IDE files
.idea/
*.iml
.vscode/

# Maven
.mvn/
EOL

# --- 4. Create Java source files ---
echo "    - Generating Java source files..."

# Main Application Class
cat > src/main/java/com/example/taskmaster/TaskmasterApplication.java << EOL
package com.example.taskmaster;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class TaskmasterApplication {

    public static void main(String[] args) {
        SpringApplication.run(TaskmasterApplication.class, args);
    }

}
EOL

# Enum: TaskStatus
cat > src/main/java/com/example/taskmaster/model/TaskStatus.java << EOL
package com.example.taskmaster.model;

public enum TaskStatus {
    PENDING,
    IN_PROGRESS,
    COMPLETED
}
EOL

# Entity: Task.java
cat > src/main/java/com/example/taskmaster/model/Task.java << EOL
package com.example.taskmaster.model;

import javax.persistence.*;

@Entity
@Table(name = "tasks")
public class Task {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false)
    private String title;
    private String description;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TaskStatus status;
    
    // Constructors, Getters, and Setters
    public Task() {}
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public TaskStatus getStatus() { return status; }
    public void setStatus(TaskStatus status) { this.status = status; }
}
EOL

# Repository Interface
cat > src/main/java/com/example/taskmaster/repository/TaskRepository.java << EOL
package com.example.taskmaster.repository;

import com.example.taskmaster.model.Task;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface TaskRepository extends JpaRepository<Task, Long> {}
EOL

# Service Interface
cat > src/main/java/com/example/taskmaster/service/TaskService.java << EOL
package com.example.taskmaster.service;

import com.example.taskmaster.model.Task;
import java.util.List;
import java.util.Optional;

public interface TaskService {
    Task createTask(Task task);
    List<Task> getAllTasks();
    Optional<Task> getTaskById(Long id);
    Optional<Task> updateTask(Long id, Task taskDetails);
    boolean deleteTask(Long id);
}
EOL

# Service Implementation
cat > src/main/java/com/example/taskmaster/service/TaskServiceImpl.java << EOL
package com.example.taskmaster.service;

import com.example.taskmaster.model.Task;
import com.example.taskmaster.model.TaskStatus;
import com.example.taskmaster.repository.TaskRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Optional;

@Service
public class TaskServiceImpl implements TaskService {
    @Autowired
    private TaskRepository taskRepository;

    @Override
    public Task createTask(Task task) {
        task.setStatus(TaskStatus.PENDING);
        return taskRepository.save(task);
    }
    @Override
    public List<Task> getAllTasks() {
        return taskRepository.findAll();
    }
    @Override
    public Optional<Task> getTaskById(Long id) {
        return taskRepository.findById(id);
    }
    @Override
    public Optional<Task> updateTask(Long id, Task taskDetails) {
        return taskRepository.findById(id).map(existingTask -> {
            existingTask.setTitle(taskDetails.getTitle());
            existingTask.setDescription(taskDetails.getDescription());
            existingTask.setStatus(taskDetails.getStatus());
            return taskRepository.save(existingTask);
        });
    }
    @Override
    public boolean deleteTask(Long id) {
        if (taskRepository.existsById(id)) {
            taskRepository.deleteById(id);
            return true;
        }
        return false;
    }
}
EOL

# Controller Class
cat > src/main/java/com/example/taskmaster/controller/TaskController.java << EOL
package com.example.taskmaster.controller;

import com.example.taskmaster.model.Task;
import com.example.taskmaster.service.TaskService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/tasks")
public class TaskController {
    @Autowired
    private TaskService taskService;

    @PostMapping
    public ResponseEntity<Task> createTask(@RequestBody Task task) {
        Task createdTask = taskService.createTask(task);
        return new ResponseEntity<>(createdTask, HttpStatus.CREATED);
    }

    @GetMapping
    public ResponseEntity<List<Task>> getAllTasks() {
        return ResponseEntity.ok(taskService.getAllTasks());
    }

    @PutMapping("/{id}")
    public ResponseEntity<Task> updateTask(@PathVariable Long id, @RequestBody Task taskDetails) {
        return taskService.updateTask(id, taskDetails)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteTask(@PathVariable Long id) {
        if (taskService.deleteTask(id)) {
            return ResponseEntity.noContent().build();
        } else {
            return ResponseEntity.notFound().build();
        }
    }
}
EOL

# --- 5. Create Resource Files ---
echo "    - Generating application.properties..."
cat > src/main/resources/application.properties << EOL
# Default Spring Boot server port
server.port=8080

# Database Configuration (for local testing, will be overridden by environment variables in containers)
spring.datasource.url=jdbc:mysql://localhost:3306/taskmasterdb?createDatabaseIfNotExist=true
spring.datasource.username=root
spring.datasource.password=your_local_db_password

# JPA/Hibernate Configuration
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
EOL

# --- 6. Create Test File ---
echo "    - Generating starter test file..."
cat > src/test/java/com/example/taskmaster/TaskmasterApplicationTests.java << EOL
package com.example.taskmaster;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest
class TaskmasterApplicationTests {

    @Test
    void contextLoads() {
        // This simple test ensures that the Spring application context
        // can start up without errors.
    }

}
EOL

# --- 7. Initialize Git Repository ---
echo "    - Initializing Git repository..."
git init -b main
git add .
git commit -m "feat: Initial project structure and complete application code"

echo ""
echo "✅ Project setup complete!"
echo "➡️ Next steps:"
echo "   1. Create a repository on GitHub."
echo "   2. Run 'git remote add origin YOUR_GITHUB_URL'."
echo "   3. Run 'git push -u origin main'."