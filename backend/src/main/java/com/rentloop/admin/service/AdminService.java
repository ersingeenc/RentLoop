package com.rentloop.admin.service;

import com.rentloop.admin.dto.AdminDtos.*;
import com.rentloop.admin.repository.AdminRepository;
import com.rentloop.catalog.category.dto.CategoryResponse;
import com.rentloop.common.error.AuthException;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class AdminService {
    private final AdminRepository db;
    public AdminService(AdminRepository db) { this.db = db; }

    @Transactional(readOnly = true)
    public List<CategoryResponse> categories() { return db.categories(); }

    public CategoryResponse save(Long id, CategoryInput input) {
        CategoryResponse current = id == null ? null : db.lockCategory(id);
        if (id != null && current == null) throw missing();
        boolean active = input.active() == null ? current == null || current.active() : input.active();
        if (!active && id != null && db.linked(id)) {
            throw new AuthException(HttpStatus.CONFLICT, "CATEGORY_IN_USE",
                    "Bu kategoriye bağlı ilan varken kategori kapatılamaz.");
        }
        return db.save(id, input, active);
    }

    public void deactivate(long id) {
        var category = db.lockCategory(id);
        if (category == null) throw missing();
        save(id, new CategoryInput(category.name(), category.description(), false));
    }

    @Transactional(readOnly = true)
    public Members users(String search, int page) {
        var list = db.users(search, page);
        return new Members(list.stream().limit(20).toList(), list.size() > 20);
    }

    public void changeRoles(long actor, long target, ManagementRoles input) {
        db.lockAdminRole();
        // A different active admin must be present even for a revocation.
        if (actor == target || !db.isAdmin(actor)) {
            throw new AuthException(HttpStatus.FORBIDDEN, "ROLE_EDIT_DENIED",
                    "Yalnız başka bir hesabın yönetim rollerini değiştirebilirsin.");
        }
        if (!db.activeUser(target)) throw missing();
        db.role(target, "ADMIN", input.admin());
        db.role(target, "MODERATOR", input.moderator());
    }

    public void firstAdmin(long uid) {
        db.lockAdminRole();
        if (!db.activeUser(uid)) throw new IllegalArgumentException("Yönetici hesabı bulunamadı.");
        db.bootstrap(uid);
    }

    private AuthException missing() {
        return new AuthException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Kayıt bulunamadı.");
    }
}
