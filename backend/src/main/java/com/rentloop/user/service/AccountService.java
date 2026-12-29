package com.rentloop.user.service;

import com.rentloop.auth.repository.AuthRepository;
import com.rentloop.common.error.AuthException;
import com.rentloop.user.dto.AccountDtos.*;
import com.rentloop.user.repository.AccountRepository;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class AccountService {
    private final AccountRepository accounts;
    private final AuthRepository auth;

    public AccountService(AccountRepository accounts, AuthRepository auth) {
        this.accounts = accounts;
        this.auth = auth;
    }

    @Transactional(readOnly = true)
    public Profile profile(long uid) {
        var user = auth.findUserSummary(uid);
        if (user == null) throw new AuthException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "Hesap bulunamadı.");
        return new Profile(uid, user.fullName(), user.email(), accounts.phone(uid),
                user.status(), user.roles(), user.permissions());
    }

    public Profile update(long uid, ProfileChange input) {
        String phone = input.phone() == null ? "" : input.phone().strip();
        if (!phone.isEmpty() && phone.replaceAll("[^0-9]", "").length() < 7) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "INVALID_PHONE", "Telefon numarasını kontrol et.");
        }
        accounts.update(uid, input.fullName().strip(), phone.isEmpty() ? null : phone);
        return profile(uid);
    }

    @Transactional(readOnly = true)
    public List<Address> list(long uid) { return accounts.list(uid); }

    public Address create(long uid, AddressInput input) { return accounts.insert(uid, input); }

    public Address edit(long uid, long id, AddressInput input) {
        check(uid, id, false);
        return accounts.updateAddress(uid, id, input);
    }

    public void remove(long uid, long id) {
        check(uid, id, true);
        accounts.deactivate(uid, id);
    }

    private void check(long uid, long id, boolean deleting) {
        if (!accounts.lock(uid, id)) {
            throw new AuthException(HttpStatus.NOT_FOUND, "ADDRESS_NOT_FOUND", "Adres bulunamadı.");
        }
        if (accounts.inUse(id, deleting)) {
            throw new AuthException(HttpStatus.CONFLICT, "ADDRESS_IN_USE", deleting
                    ? "Bir ilanda veya açık kiralamada kullanılan adres kaldırılamaz."
                    : "Açık kiralaması olan ilanın teslim adresi değiştirilemez.");
        }
    }
}
