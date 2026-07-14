package com.simplestorage.backend.repository;
import com.simplestorage.backend.model.Post;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
public interface PostRepository extends JpaRepository<Post, Long> {
    List<Post> findAllByOrderByCreatedAtDesc();
    @Transactional
    void deleteByAuthorId(Long authorId);
}
