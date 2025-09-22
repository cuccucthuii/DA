package org.example.cinema_reservation_system.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.example.cinema_reservation_system.utils.enums.TrangThaiRole;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Entity
@Table(name = "vai_tro")
public class Role {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_role")
    private Integer idRole;

    @Column(name = "ten_vai_tro", nullable = false, unique = true, length = 100)
    private String tenVaiTro;

    @Enumerated(EnumType.STRING)
    @Column(name = "trang_thai", nullable = false)
    private TrangThaiRole trangThai = TrangThaiRole.HOAT_DONG;
}
