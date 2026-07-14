package com.simplestorage.backend.repository;
import com.simplestorage.backend.model.Log;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
public interface LogRepository extends JpaRepository<Log, Long> {
    List<Log> findByLevelOrderByCreatedAtDesc(String level);
    List<Log> findTop50ByOrderByCreatedAtDesc();
    List<Log> findTop50ByLevelNotOrderByCreatedAtDesc(String level);
    @Transactional
    void deleteByUserId(Long userId);
}
