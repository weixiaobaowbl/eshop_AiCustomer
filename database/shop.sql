/*
Navicat MySQL Data Transfer

Source Server         : pymysql
Source Server Version : 50744
Source Host           : localhost:3306
Source Database       : shop

Target Server Type    : MYSQL
Target Server Version : 50744
File Encoding         : 65001

Date: 2026-10-23 17:50:49
*/

CREATE DATABASE IF NOT EXISTS `shop` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `shop`;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;

-- ----------------------------
-- Table structure for addresses
-- ----------------------------
DROP TABLE IF EXISTS `addresses`;
CREATE TABLE `addresses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `receiver_name` varchar(100) NOT NULL COMMENT '收货人姓名',
  `receiver_phone` varchar(20) NOT NULL COMMENT '收货人电话',
  `province` varchar(50) DEFAULT NULL COMMENT '省',
  `city` varchar(50) DEFAULT NULL COMMENT '市',
  `district` varchar(100) DEFAULT NULL COMMENT '区',
  `detail_address` varchar(200) DEFAULT NULL COMMENT '详细地址',
  `is_default` int(11) DEFAULT '0' COMMENT '是否默认地址: 0否 1是',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_is_default` (`is_default`),
  CONSTRAINT `addresses_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=66 DEFAULT CHARSET=utf8mb4 COMMENT='用户地址表';

-- ----------------------------
-- Records of addresses
-- ----------------------------
INSERT INTO `addresses` VALUES ('1', '1', '用户1', '13844637513', '上海市', '上海市', '朝阳区', '学院路413号15栋702室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('2', '1', '用户1', '13837808434', '湖北省', '武汉市', '朝阳区', '文化路304号19栋711室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('3', '2', '用户2', '13874171782', '四川省', '成都市', '武侯区', '解放路144号1栋104室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('4', '2', '用户2', '13884810522', '广东省', '广州市', '南山区', '中山路308号3栋179室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('5', '2', '用户2', '13864079023', '上海市', '上海市', '南山区', '文化路184号5栋222室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('6', '3', '用户3', '13853806137', '广东省', '深圳市', '浦东新区', '学院路797号4栋591室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('7', '4', '用户4', '13869566631', '北京市', '北京市', '天河区', '解放路965号11栋770室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('8', '5', '用户5', '13867406361', '四川省', '成都市', '西湖区', '人民路465号8栋898室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('9', '5', '用户5', '13864722844', '江苏省', '无锡市', '天河区', '学院路943号4栋515室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('10', '6', '用户6', '13813758674', '湖北省', '宜昌市', '朝阳区', '中山路230号15栋681室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('11', '6', '用户6', '13824512481', '山东省', '青岛市', '天河区', '解放路185号12栋286室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('12', '6', '用户6', '13849644628', '四川省', '成都市', '海淀区', '建设路198号18栋513室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('13', '7', '用户7', '13899969939', '广东省', '深圳市', '天河区', '建设路685号17栋466室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('14', '7', '用户7', '13837245509', '上海市', '上海市', '武侯区', '文化路452号6栋256室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('15', '8', '用户8', '13831402158', '上海市', '上海市', '浦东新区', '中山路676号13栋106室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('16', '8', '用户8', '13897978933', '四川省', '绵阳市', '武侯区', '建设路27号20栋977室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('17', '9', '用户9', '13849217147', '广东省', '东莞市', '浦东新区', '中山路638号10栋755室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('18', '10', '用户10', '13882075074', '浙江省', '温州市', '武侯区', '建设路245号15栋871室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('19', '10', '用户10', '13823999241', '山东省', '济南市', '洪山区', '人民路215号18栋894室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('20', '11', '用户11', '13899817479', '上海市', '上海市', '武侯区', '中山路504号5栋288室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('21', '11', '用户11', '13815506976', '四川省', '绵阳市', '朝阳区', '学院路559号18栋798室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('22', '11', '用户11', '13822499118', '四川省', '绵阳市', '海淀区', '解放路650号1栋463室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('23', '12', '用户12', '13874361589', '江苏省', '苏州市', '洪山区', '科技路64号20栋554室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('24', '12', '用户12', '13837052859', '山东省', '青岛市', '南山区', '中山路584号10栋703室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('25', '12', '用户12', '13852457411', '山东省', '济南市', '洪山区', '科技路593号5栋920室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('26', '13', '用户13', '13869196682', '浙江省', '杭州市', '朝阳区', '解放路723号9栋142室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('27', '13', '用户13', '13859845554', '上海市', '上海市', '海淀区', '科技路200号11栋805室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('28', '13', '用户13', '13843755598', '北京市', '北京市', '浦东新区', '建设路201号10栋205室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('29', '14', '用户14', '13810909286', '北京市', '北京市', '武侯区', '科技路278号2栋784室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('30', '14', '用户14', '13879874347', '江苏省', '苏州市', '浦东新区', '人民路860号8栋131室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('31', '15', '用户15', '13883163368', '上海市', '上海市', '海淀区', '学院路645号19栋450室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('32', '15', '用户15', '13885913981', '山东省', '济南市', '武侯区', '解放路943号18栋900室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('33', '15', '用户15', '13836369673', '山东省', '济南市', '海淀区', '人民路319号5栋484室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('34', '16', '用户16', '13859061572', '江苏省', '无锡市', '西湖区', '中山路559号13栋762室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('35', '16', '用户16', '13868826997', '浙江省', '温州市', '天河区', '人民路917号7栋820室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('36', '16', '用户16', '13847005345', '湖北省', '宜昌市', '南山区', '解放路874号17栋831室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('37', '17', '用户17', '13831833872', '上海市', '上海市', '朝阳区', '学院路986号10栋179室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('38', '17', '用户17', '13854789327', '广东省', '广州市', '朝阳区', '解放路780号3栋365室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('39', '17', '用户17', '13839223767', '山东省', '青岛市', '浦东新区', '中山路177号4栋443室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('40', '18', '用户18', '13819981747', '上海市', '上海市', '朝阳区', '科技路485号11栋508室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('41', '18', '用户18', '13826039478', '山东省', '济南市', '西湖区', '科技路342号20栋966室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('42', '18', '用户18', '13872576885', '山东省', '青岛市', '南山区', '人民路151号14栋221室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('43', '19', '用户19', '13892973859', '广东省', '广州市', '南山区', '文化路178号6栋596室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('44', '20', '用户20', '13844482729', '湖北省', '武汉市', '西湖区', '文化路737号3栋212室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('45', '20', '用户20', '13840184157', '上海市', '上海市', '西湖区', '科技路861号11栋274室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('46', '20', '用户20', '13823305932', '山东省', '济南市', '浦东新区', '文化路764号1栋107室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('47', '21', '用户21', '13830070037', '浙江省', '杭州市', '洪山区', '解放路696号4栋115室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('48', '22', '用户22', '13810210014', '上海市', '上海市', '浦东新区', '文化路237号11栋289室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('49', '22', '用户22', '13864433456', '山东省', '青岛市', '浦东新区', '文化路884号8栋695室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('50', '23', '用户23', '13893640207', '四川省', '绵阳市', '海淀区', '文化路980号7栋423室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('51', '24', '用户24', '13811858986', '浙江省', '宁波市', '南山区', '学院路856号16栋677室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('52', '24', '用户24', '13873153846', '上海市', '上海市', '浦东新区', '学院路109号15栋265室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('53', '24', '用户24', '13835504669', '四川省', '成都市', '西湖区', '人民路686号8栋145室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('54', '25', '用户25', '13813960903', '湖北省', '宜昌市', '南山区', '科技路659号4栋954室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('55', '25', '用户25', '13867047693', '广东省', '东莞市', '浦东新区', '建设路617号11栋490室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('56', '26', '用户26', '13899123602', '山东省', '青岛市', '洪山区', '解放路839号20栋417室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('57', '26', '用户26', '13827579245', '四川省', '成都市', '天河区', '解放路834号19栋949室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('58', '27', '用户27', '13852259565', '四川省', '成都市', '西湖区', '人民路393号15栋444室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('59', '27', '用户27', '13882879212', '湖北省', '武汉市', '海淀区', '人民路822号1栋672室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('60', '28', '用户28', '13859315053', '湖北省', '武汉市', '南山区', '建设路672号9栋839室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('61', '29', '用户29', '13858679252', '广东省', '深圳市', '洪山区', '科技路699号5栋319室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('62', '30', '用户30', '13847504283', '山东省', '济南市', '朝阳区', '解放路432号8栋645室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('63', '30', '用户30', '13830665391', '上海市', '上海市', '南山区', '解放路674号13栋688室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('64', '30', '用户30', '13831411804', '湖北省', '宜昌市', '海淀区', '学院路56号5栋470室', '0', '2026-10-23 17:10:55', '2026-10-23 17:10:55');
INSERT INTO `addresses` VALUES ('65', '31', '用户31', '13885145372', '四川省', '成都市', '浦东新区', '中山路952号11栋922室', '1', '2026-10-23 17:10:55', '2026-10-23 17:10:55');

-- ----------------------------
-- Table structure for after_sales
-- ----------------------------
DROP TABLE IF EXISTS `after_sales`;
CREATE TABLE `after_sales` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `after_sale_no` varchar(64) NOT NULL COMMENT '售后单号',
  `order_id` int(11) NOT NULL COMMENT '关联订单ID',
  `order_item_id` int(11) DEFAULT NULL COMMENT '关联订单项ID',
  `user_id` int(11) NOT NULL COMMENT '申请用户ID',
  `type` varchar(30) NOT NULL COMMENT '售后类型: return_refund/exchange',
  `reason` varchar(200) NOT NULL COMMENT '售后原因',
  `description` text COMMENT '详细描述',
  `images` json DEFAULT NULL COMMENT '凭证图片URL列表',
  `refund_amount` decimal(10,2) DEFAULT '0.00' COMMENT '退款金额',
  `status` varchar(30) NOT NULL DEFAULT 'pending' COMMENT '状态',
  `admin_remark` varchar(500) DEFAULT NULL COMMENT '管理员处理备注',
  `applied_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
  `processed_at` timestamp NULL DEFAULT NULL COMMENT '处理时间',
  `completed_at` timestamp NULL DEFAULT NULL COMMENT '完成时间',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `after_sale_no` (`after_sale_no`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  CONSTRAINT `after_sales_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `after_sales_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=70 DEFAULT CHARSET=utf8mb4 COMMENT='售后记录表';

-- ----------------------------
-- Records of after_sales
-- ----------------------------
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('19', 'AFT20261023799574', '8', null, '16', 'exchange', '与描述不符', '用户反馈：与描述不符，订单号：8', null, '0.00', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-09 12:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('20', 'AFT20261023136659', '25', null, '2', 'repair', '商品质量问题', '用户反馈：商品质量问题，订单号：25', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-09-27 03:54:07', '2026-10-07 22:54:07', '2026-09-23 03:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('21', 'AFT20261023188805', '52', null, '27', 'return', '商品质量问题', '用户反馈：商品质量问题，订单号：52', null, '1847.19', 'completed', null, '2026-10-23 15:54:07', '2026-10-02 02:54:07', '2026-10-08 04:54:07', '2026-10-01 02:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('22', 'AFT20261023694176', '51', null, '20', 'exchange', '其他原因', '用户反馈：其他原因，订单号：51', null, '0.00', 'rejected', null, '2026-10-23 15:54:07', '2026-10-18 09:54:07', null, '2026-10-13 09:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('23', 'AFT20261023941521', '31', null, '27', 'return', '发错商品', '用户反馈：发错商品，订单号：31', null, '717.24', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-07 21:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('24', 'AFT20261023752111', '58', null, '16', 'exchange', '发错商品', '用户反馈：发错商品，订单号：58', null, '0.00', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-22 16:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('25', 'AFT20261023869288', '16', null, '14', 'exchange', '商品质量问题', '用户反馈：商品质量问题，订单号：16', null, '0.00', 'approved', null, '2026-10-23 15:54:07', '2026-10-04 14:54:07', null, '2026-10-02 14:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('26', 'AFT20261023161592', '23', null, '16', 'return', '与描述不符', '用户反馈：与描述不符，订单号：23', null, '3258.25', 'completed', null, '2026-10-23 15:54:07', '2026-09-24 06:54:07', '2026-10-05 23:54:07', '2026-09-23 06:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('27', 'AFT20261023489357', '59', null, '5', 'exchange', '与描述不符', '用户反馈：与描述不符，订单号：59', null, '0.00', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-09-30 05:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('28', 'AFT20261023120219', '1', null, '15', 'return', '收到商品破损', '用户反馈：收到商品破损，订单号：1', null, '1319.05', 'completed', null, '2026-10-23 15:54:07', '2026-10-26 10:54:07', '2026-10-28 01:54:07', '2026-10-23 10:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('29', 'AFT20261023620507', '5', null, '25', 'repair', '发错商品', '用户反馈：发错商品，订单号：5', null, '0.00', 'approved', null, '2026-10-23 15:54:07', '2026-10-07 21:54:07', null, '2026-10-05 21:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('30', 'AFT20261023747693', '23', null, '16', 'return', '与描述不符', '用户反馈：与描述不符，订单号：23', null, '3182.60', 'completed', null, '2026-10-23 15:54:07', '2026-10-14 21:54:07', '2026-10-23 06:54:07', '2026-10-13 21:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('31', 'AFT20261023597363', '33', null, '28', 'exchange', '与描述不符', '用户反馈：与描述不符，订单号：33', null, '0.00', 'processing', null, '2026-10-23 15:54:07', '2026-10-17 14:54:07', null, '2026-10-13 14:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('32', 'AFT20261023284287', '16', null, '14', 'exchange', '商品质量问题', '用户反馈：商品质量问题，订单号：16', null, '0.00', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-09-27 07:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('33', 'AFT20261023160367', '24', null, '18', 'return', '不想要了', '用户反馈：不想要了，订单号：24', null, '909.42', 'rejected', null, '2026-10-23 15:54:07', '2026-10-02 12:54:07', null, '2026-10-01 12:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('34', 'AFT20261023538259', '60', null, '14', 'return', '不想要了', '用户反馈：不想要了，订单号：60', null, '3619.71', 'completed', null, '2026-10-23 15:54:07', '2026-10-22 07:54:07', '2026-11-02 12:54:07', '2026-10-21 07:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('35', 'AFT20261023884517', '19', null, '29', 'repair', '商品质量问题', '用户反馈：商品质量问题，订单号：19', null, '0.00', 'rejected', null, '2026-10-23 15:54:07', '2026-10-04 03:54:07', null, '2026-10-03 03:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('36', 'AFT20261023376233', '15', null, '7', 'exchange', '发错商品', '用户反馈：发错商品，订单号：15', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-06 07:54:07', '2026-10-08 14:54:07', '2026-10-02 07:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('37', 'AFT20261023260055', '28', null, '16', 'return', '尺寸不合适', '用户反馈：尺寸不合适，订单号：28', null, '2652.79', 'processing', null, '2026-10-23 15:54:07', '2026-10-08 10:54:07', null, '2026-10-03 10:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('38', 'AFT20261023720832', '43', null, '14', 'repair', '不想要了', '用户反馈：不想要了，订单号：43', null, '0.00', 'processing', null, '2026-10-23 15:54:07', '2026-10-04 13:54:07', null, '2026-10-02 13:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('39', 'AFT20261023843026', '22', null, '20', 'return', '发错商品', '用户反馈：发错商品，订单号：22', null, '3043.52', 'completed', null, '2026-10-23 15:54:07', '2026-10-13 00:54:07', '2026-10-17 20:54:07', '2026-10-08 00:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('40', 'AFT20261023897545', '43', null, '14', 'return', '不想要了', '用户反馈：不想要了，订单号：43', null, '3206.26', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-02 04:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('41', 'AFT20261023401164', '32', null, '25', 'exchange', '与描述不符', '用户反馈：与描述不符，订单号：32', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-03 20:54:07', '2026-10-06 08:54:07', '2026-09-30 20:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('42', 'AFT20261023683718', '52', null, '27', 'return', '尺寸不合适', '用户反馈：尺寸不合适，订单号：52', null, '2431.06', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-18 23:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('43', 'AFT20261023700742', '35', null, '23', 'exchange', '发错商品', '用户反馈：发错商品，订单号：35', null, '0.00', 'processing', null, '2026-10-23 15:54:07', '2026-10-23 17:54:07', null, '2026-10-21 17:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('44', 'AFT20261023879580', '19', null, '29', 'exchange', '商品质量问题', '用户反馈：商品质量问题，订单号：19', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-04 06:54:07', '2026-10-15 11:54:07', '2026-09-30 06:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('45', 'AFT20261023687396', '47', null, '24', 'exchange', '尺寸不合适', '用户反馈：尺寸不合适，订单号：47', null, '0.00', 'rejected', null, '2026-10-23 15:54:07', '2026-09-29 01:54:07', null, '2026-09-26 01:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('46', 'AFT20261023189427', '27', null, '24', 'return', '发错商品', '用户反馈：发错商品，订单号：27', null, '2425.11', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-11 04:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('47', 'AFT20261023987821', '26', null, '15', 'exchange', '尺寸不合适', '用户反馈：尺寸不合适，订单号：26', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-20 17:54:07', '2026-11-01 20:54:07', '2026-10-19 17:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('48', 'AFT20261023100432', '1', null, '15', 'return', '商品质量问题', '用户反馈：商品质量问题，订单号：1', null, '1219.20', 'approved', null, '2026-10-23 15:54:07', '2026-10-14 13:54:07', null, '2026-10-10 13:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('49', 'AFT20261023274584', '47', null, '24', 'repair', '不想要了', '用户反馈：不想要了，订单号：47', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-22 01:54:07', '2026-10-25 18:54:07', '2026-10-21 01:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('50', 'AFT20261023735765', '28', null, '16', 'exchange', '与描述不符', '用户反馈：与描述不符，订单号：28', null, '0.00', 'processing', null, '2026-10-23 15:54:07', '2026-10-25 05:54:07', null, '2026-10-20 05:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('51', 'AFT20261023691197', '56', null, '20', 'return', '发错商品', '用户反馈：发错商品，订单号：56', null, '3341.39', 'completed', null, '2026-10-23 15:54:07', '2026-10-06 06:54:07', '2026-10-16 19:54:07', '2026-10-01 06:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('52', 'AFT20261023606800', '47', null, '24', 'return', '商品质量问题', '用户反馈：商品质量问题，订单号：47', null, '1502.25', 'completed', null, '2026-10-23 15:54:07', '2026-09-30 15:54:07', '2026-10-04 00:54:07', '2026-09-26 15:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('53', 'AFT20261023777420', '26', null, '15', 'return', '尺寸不合适', '用户反馈：尺寸不合适，订单号：26', null, '2091.72', 'completed', null, '2026-10-23 15:54:07', '2026-10-15 16:54:07', '2026-10-18 06:54:07', '2026-10-10 16:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('54', 'AFT20261023533809', '36', null, '22', 'exchange', '发错商品', '用户反馈：发错商品，订单号：36', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-02 22:54:07', '2026-10-06 20:54:07', '2026-10-01 22:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('55', 'AFT20261023153245', '38', null, '21', 'exchange', '其他原因', '用户反馈：其他原因，订单号：38', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-09-27 18:54:07', '2026-10-08 16:54:07', '2026-09-25 18:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('56', 'AFT20261023739910', '62', null, '15', 'return', '收到商品破损', '用户反馈：收到商品破损，订单号：62', null, '1627.82', 'completed', null, '2026-10-23 15:54:07', '2026-09-28 16:54:07', '2026-10-03 15:54:07', '2026-09-26 16:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('57', 'AFT20261023559791', '14', null, '7', 'return', '商品质量问题', '用户反馈：商品质量问题，订单号：14', null, '3194.78', 'rejected', null, '2026-10-23 15:54:07', '2026-09-29 04:54:07', null, '2026-09-27 04:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('58', 'AFT20261023635418', '1', null, '15', 'repair', '发错商品', '用户反馈：发错商品，订单号：1', null, '0.00', 'approved', null, '2026-10-23 15:54:07', '2026-10-20 04:54:07', null, '2026-10-16 04:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('59', 'AFT20261023257525', '48', null, '23', 'exchange', '其他原因', '用户反馈：其他原因，订单号：48', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-09-27 06:54:07', '2026-10-04 22:54:07', '2026-09-26 06:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('60', 'AFT20261023828802', '14', null, '7', 'exchange', '发错商品', '用户反馈：发错商品，订单号：14', null, '0.00', 'rejected', null, '2026-10-23 15:54:07', '2026-10-16 19:54:07', null, '2026-10-11 19:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('61', 'AFT20261023461347', '4', null, '16', 'repair', '不想要了', '用户反馈：不想要了，订单号：4', null, '0.00', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-09-27 23:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('62', 'AFT20261023444432', '19', null, '29', 'return', '发错商品', '用户反馈：发错商品，订单号：19', null, '634.24', 'completed', null, '2026-10-23 15:54:07', '2026-10-10 15:54:07', '2026-10-18 18:54:07', '2026-10-06 15:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('63', 'AFT20261023739492', '40', null, '9', 'repair', '收到商品破损', '用户反馈：收到商品破损，订单号：40', null, '0.00', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-19 22:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('64', 'AFT20261023682989', '14', null, '7', 'exchange', '收到商品破损', '用户反馈：收到商品破损，订单号：14', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-09-26 07:54:07', '2026-10-10 05:54:07', '2026-09-25 07:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('65', 'AFT20261023727821', '25', null, '2', 'return', '其他原因', '用户反馈：其他原因，订单号：25', null, '1922.46', 'processing', null, '2026-10-23 15:54:07', '2026-10-22 09:54:07', null, '2026-10-20 09:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('66', 'AFT20261023787934', '45', null, '30', 'repair', '发错商品', '用户反馈：发错商品，订单号：45', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-19 00:54:07', '2026-10-22 23:54:07', '2026-10-15 00:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('67', 'AFT20261023625400', '24', null, '18', 'return', '尺寸不合适', '用户反馈：尺寸不合适，订单号：24', null, '999.44', 'pending', null, '2026-10-23 15:54:07', null, null, '2026-10-23 13:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('68', 'AFT20261023374199', '44', null, '9', 'exchange', '收到商品破损', '用户反馈：收到商品破损，订单号：44', null, '0.00', 'completed', null, '2026-10-23 15:54:07', '2026-10-24 04:54:07', '2026-10-27 12:54:07', '2026-10-22 04:54:07');
INSERT INTO `after_sales` (`id`, `after_sale_no`, `order_id`, `order_item_id`, `user_id`, `type`, `reason`, `description`, `images`, `refund_amount`, `status`, `admin_remark`, `applied_at`, `processed_at`, `completed_at`, `created_at`) VALUES ('69', 'AFT20261023205449', '28', null, '16', 'return', '其他原因', '用户反馈：其他原因，订单号：28', null, '4172.68', 'completed', null, '2026-10-23 15:54:07', '2026-10-05 06:54:07', '2026-10-14 22:54:07', '2026-10-02 06:54:07');

-- ----------------------------
-- Table structure for cart_items
-- ----------------------------
DROP TABLE IF EXISTS `cart_items`;
CREATE TABLE `cart_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `product_id` int(11) NOT NULL COMMENT '商品ID',
  `quantity` int(11) DEFAULT '1' COMMENT '数量',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_product_id` (`product_id`),
  CONSTRAINT `cart_items_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cart_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COMMENT='购物车项表';

-- ----------------------------
-- Records of cart_items
-- ----------------------------
INSERT INTO `cart_items` VALUES ('1', '1', '10', '1', '2026-10-23 16:56:37');

-- ----------------------------
-- Table structure for categories
-- ----------------------------
DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL COMMENT '分类名称',
  `sort_order` int(11) DEFAULT '0' COMMENT '排序',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COMMENT='商品分类表';

-- ----------------------------
-- Records of categories
-- ----------------------------
INSERT INTO `categories` VALUES ('1', 'MobilePhone', '0', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('2', 'Laptop', '1', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('3', 'Tablet', '2', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('4', 'Electronics', '3', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('5', 'MenClothing', '4', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('6', 'WomenClothing', '5', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('7', 'Snacks', '6', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('8', 'Food', '7', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('9', 'BeautyCare', '8', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('10', 'Fitness', '9', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('11', 'Books', '10', '2026-10-23 15:53:50');
INSERT INTO `categories` VALUES ('12', 'Home', '11', '2026-10-23 15:53:50');

-- ----------------------------
-- Table structure for conversations
-- ----------------------------
DROP TABLE IF EXISTS `conversations`;
CREATE TABLE `conversations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户 ID',
  `title` varchar(200) NOT NULL DEFAULT '新对话' COMMENT '会话标题',
  `agent_type` varchar(50) DEFAULT NULL COMMENT '主要处理的 Agent 类型',
  `status` varchar(20) NOT NULL DEFAULT 'active' COMMENT '状态：active/archived',
  `message_count` int(11) NOT NULL DEFAULT '0' COMMENT '消息数量',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_updated_at` (`updated_at`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COMMENT='对话会话表';

-- ----------------------------
-- Records of conversations
-- ----------------------------
INSERT INTO `conversations` VALUES ('1', '1', 'Test Conversation', 'presales', 'active', '2', '2026-10-21 10:32:31', '2026-10-21 10:32:36');
INSERT INTO `conversations` VALUES ('2', '1', '推荐一款适合学生的手机', null, 'active', '1', '2026-10-21 10:41:18', '2026-10-21 10:41:18');
INSERT INTO `conversations` VALUES ('3', '1', '推荐一款适合学生的手机', null, 'active', '1', '2026-10-21 10:41:35', '2026-10-21 10:41:36');
INSERT INTO `conversations` VALUES ('4', '1', '推荐一款适合学生的手机', null, 'active', '1', '2026-10-21 10:41:52', '2026-10-21 10:41:52');
INSERT INTO `conversations` VALUES ('5', '1', '推荐一款适合学生的手机', null, 'active', '1', '2026-10-21 10:42:13', '2026-10-21 10:42:13');
INSERT INTO `conversations` VALUES ('6', '1', '推荐一款适合学生的手机', null, 'active', '4', '2026-10-21 10:44:57', '2026-10-21 10:45:44');
INSERT INTO `conversations` VALUES ('7', '1', '推荐一款适合学生的手机', null, 'active', '2', '2026-10-21 11:16:47', '2026-10-21 11:16:54');
INSERT INTO `conversations` VALUES ('8', '1', '如何退货？', null, 'active', '2', '2026-10-21 11:17:06', '2026-10-21 11:17:13');
INSERT INTO `conversations` VALUES ('9', '1', '推荐一款适合学生的手机', null, 'active', '2', '2026-10-21 11:30:16', '2026-10-21 11:30:23');
INSERT INTO `conversations` VALUES ('10', '1', '推荐一款适合学生的手机', null, 'active', '2', '2026-10-21 11:58:58', '2026-10-21 11:59:04');
INSERT INTO `conversations` VALUES ('11', '1', '推荐一款适合学生的手机', null, 'active', '2', '2026-10-21 14:08:26', '2026-10-21 14:08:33');

-- ----------------------------
-- Table structure for conversation_messages
-- ----------------------------
DROP TABLE IF EXISTS `conversation_messages`;
CREATE TABLE `conversation_messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `conversation_id` int(11) NOT NULL COMMENT '对话ID',
  `sender_type` enum('customer','agent','system') NOT NULL COMMENT '发送者类型',
  `sender_name` varchar(50) NOT NULL COMMENT '发送者名称',
  `message_content` text NOT NULL COMMENT '消息内容',
  `message_type` enum('text','image','file','system') DEFAULT 'text' COMMENT '消息类型',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_conversation_id` (`conversation_id`),
  KEY `idx_sender_type` (`sender_type`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `conversation_messages_ibfk_1` FOREIGN KEY (`conversation_id`) REFERENCES `customer_conversations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=196 DEFAULT CHARSET=utf8mb4 COMMENT='对话消息表';

-- ----------------------------
-- Records of conversation_messages
-- ----------------------------
INSERT INTO `conversation_messages` VALUES ('1', '1', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-27 15:53:50');
INSERT INTO `conversation_messages` VALUES ('2', '1', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-27 15:56:50');
INSERT INTO `conversation_messages` VALUES ('3', '2', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-03 15:53:50');
INSERT INTO `conversation_messages` VALUES ('4', '2', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-03 15:56:50');
INSERT INTO `conversation_messages` VALUES ('5', '2', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-03 15:59:50');
INSERT INTO `conversation_messages` VALUES ('6', '2', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-03 16:02:50');
INSERT INTO `conversation_messages` VALUES ('7', '2', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-03 16:05:50');
INSERT INTO `conversation_messages` VALUES ('8', '3', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-24 15:53:50');
INSERT INTO `conversation_messages` VALUES ('9', '3', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-24 15:56:50');
INSERT INTO `conversation_messages` VALUES ('10', '3', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-24 15:59:50');
INSERT INTO `conversation_messages` VALUES ('11', '3', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-24 16:02:50');
INSERT INTO `conversation_messages` VALUES ('12', '3', 'customer', '用户', '这是第5条消息内容', 'text', '2026-09-24 16:05:50');
INSERT INTO `conversation_messages` VALUES ('13', '3', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-09-24 16:08:50');
INSERT INTO `conversation_messages` VALUES ('14', '4', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-29 15:53:50');
INSERT INTO `conversation_messages` VALUES ('15', '4', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-29 15:56:50');
INSERT INTO `conversation_messages` VALUES ('16', '4', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-29 15:59:50');
INSERT INTO `conversation_messages` VALUES ('17', '4', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-29 16:02:50');
INSERT INTO `conversation_messages` VALUES ('18', '5', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-06 15:53:50');
INSERT INTO `conversation_messages` VALUES ('19', '5', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-06 15:56:50');
INSERT INTO `conversation_messages` VALUES ('20', '6', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-13 15:53:50');
INSERT INTO `conversation_messages` VALUES ('21', '6', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-13 15:56:50');
INSERT INTO `conversation_messages` VALUES ('22', '6', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-13 15:59:50');
INSERT INTO `conversation_messages` VALUES ('23', '6', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-13 16:02:50');
INSERT INTO `conversation_messages` VALUES ('24', '7', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-23 15:53:50');
INSERT INTO `conversation_messages` VALUES ('25', '7', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-23 15:56:50');
INSERT INTO `conversation_messages` VALUES ('26', '7', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-23 15:59:50');
INSERT INTO `conversation_messages` VALUES ('27', '8', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-09 15:53:50');
INSERT INTO `conversation_messages` VALUES ('28', '8', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-09 15:56:50');
INSERT INTO `conversation_messages` VALUES ('29', '8', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-09 15:59:50');
INSERT INTO `conversation_messages` VALUES ('30', '9', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-17 15:53:50');
INSERT INTO `conversation_messages` VALUES ('31', '9', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-17 15:56:50');
INSERT INTO `conversation_messages` VALUES ('32', '10', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-07 15:53:50');
INSERT INTO `conversation_messages` VALUES ('33', '10', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-07 15:56:50');
INSERT INTO `conversation_messages` VALUES ('34', '10', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-07 15:59:50');
INSERT INTO `conversation_messages` VALUES ('35', '10', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-07 16:02:50');
INSERT INTO `conversation_messages` VALUES ('36', '10', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-07 16:05:50');
INSERT INTO `conversation_messages` VALUES ('37', '10', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-10-07 16:08:50');
INSERT INTO `conversation_messages` VALUES ('38', '11', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-14 15:53:50');
INSERT INTO `conversation_messages` VALUES ('39', '11', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-14 15:56:50');
INSERT INTO `conversation_messages` VALUES ('40', '11', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-14 15:59:50');
INSERT INTO `conversation_messages` VALUES ('41', '12', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-30 15:53:50');
INSERT INTO `conversation_messages` VALUES ('42', '12', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-30 15:56:50');
INSERT INTO `conversation_messages` VALUES ('43', '12', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-30 15:59:50');
INSERT INTO `conversation_messages` VALUES ('44', '12', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-30 16:02:50');
INSERT INTO `conversation_messages` VALUES ('45', '12', 'customer', '用户', '这是第5条消息内容', 'text', '2026-09-30 16:05:50');
INSERT INTO `conversation_messages` VALUES ('46', '13', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-23 15:53:50');
INSERT INTO `conversation_messages` VALUES ('47', '13', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-23 15:56:50');
INSERT INTO `conversation_messages` VALUES ('48', '13', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-23 15:59:50');
INSERT INTO `conversation_messages` VALUES ('49', '14', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-25 15:53:50');
INSERT INTO `conversation_messages` VALUES ('50', '14', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-25 15:56:50');
INSERT INTO `conversation_messages` VALUES ('51', '15', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-30 15:53:50');
INSERT INTO `conversation_messages` VALUES ('52', '15', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-30 15:56:50');
INSERT INTO `conversation_messages` VALUES ('53', '16', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-21 15:53:50');
INSERT INTO `conversation_messages` VALUES ('54', '16', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-21 15:56:50');
INSERT INTO `conversation_messages` VALUES ('55', '16', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-21 15:59:50');
INSERT INTO `conversation_messages` VALUES ('56', '16', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-21 16:02:50');
INSERT INTO `conversation_messages` VALUES ('57', '16', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-21 16:05:50');
INSERT INTO `conversation_messages` VALUES ('58', '17', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-25 15:53:50');
INSERT INTO `conversation_messages` VALUES ('59', '17', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-25 15:56:50');
INSERT INTO `conversation_messages` VALUES ('60', '17', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-25 15:59:50');
INSERT INTO `conversation_messages` VALUES ('61', '17', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-25 16:02:50');
INSERT INTO `conversation_messages` VALUES ('62', '18', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-25 15:53:50');
INSERT INTO `conversation_messages` VALUES ('63', '18', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-25 15:56:50');
INSERT INTO `conversation_messages` VALUES ('64', '18', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-25 15:59:50');
INSERT INTO `conversation_messages` VALUES ('65', '19', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-10 15:53:50');
INSERT INTO `conversation_messages` VALUES ('66', '19', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-10 15:56:50');
INSERT INTO `conversation_messages` VALUES ('67', '19', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-10 15:59:50');
INSERT INTO `conversation_messages` VALUES ('68', '19', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-10 16:02:50');
INSERT INTO `conversation_messages` VALUES ('69', '20', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-10 15:53:50');
INSERT INTO `conversation_messages` VALUES ('70', '20', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-10 15:56:50');
INSERT INTO `conversation_messages` VALUES ('71', '20', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-10 15:59:50');
INSERT INTO `conversation_messages` VALUES ('72', '20', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-10 16:02:50');
INSERT INTO `conversation_messages` VALUES ('73', '21', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-21 15:53:50');
INSERT INTO `conversation_messages` VALUES ('74', '21', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-21 15:56:50');
INSERT INTO `conversation_messages` VALUES ('75', '21', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-21 15:59:50');
INSERT INTO `conversation_messages` VALUES ('76', '21', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-21 16:02:50');
INSERT INTO `conversation_messages` VALUES ('77', '22', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-06 15:53:50');
INSERT INTO `conversation_messages` VALUES ('78', '22', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-06 15:56:50');
INSERT INTO `conversation_messages` VALUES ('79', '22', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-06 15:59:50');
INSERT INTO `conversation_messages` VALUES ('80', '22', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-06 16:02:50');
INSERT INTO `conversation_messages` VALUES ('81', '23', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-25 15:53:50');
INSERT INTO `conversation_messages` VALUES ('82', '23', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-25 15:56:50');
INSERT INTO `conversation_messages` VALUES ('83', '24', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-04 15:53:50');
INSERT INTO `conversation_messages` VALUES ('84', '24', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-04 15:56:50');
INSERT INTO `conversation_messages` VALUES ('85', '24', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-04 15:59:50');
INSERT INTO `conversation_messages` VALUES ('86', '24', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-04 16:02:50');
INSERT INTO `conversation_messages` VALUES ('87', '24', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-04 16:05:50');
INSERT INTO `conversation_messages` VALUES ('88', '25', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-23 15:53:50');
INSERT INTO `conversation_messages` VALUES ('89', '25', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-23 15:56:50');
INSERT INTO `conversation_messages` VALUES ('90', '25', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-23 15:59:50');
INSERT INTO `conversation_messages` VALUES ('91', '25', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-23 16:02:50');
INSERT INTO `conversation_messages` VALUES ('92', '25', 'customer', '用户', '这是第5条消息内容', 'text', '2026-09-23 16:05:50');
INSERT INTO `conversation_messages` VALUES ('93', '25', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-09-23 16:08:50');
INSERT INTO `conversation_messages` VALUES ('94', '26', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-14 15:53:50');
INSERT INTO `conversation_messages` VALUES ('95', '26', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-14 15:56:50');
INSERT INTO `conversation_messages` VALUES ('96', '26', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-14 15:59:50');
INSERT INTO `conversation_messages` VALUES ('97', '27', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-16 15:53:50');
INSERT INTO `conversation_messages` VALUES ('98', '27', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-16 15:56:50');
INSERT INTO `conversation_messages` VALUES ('99', '27', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-16 15:59:50');
INSERT INTO `conversation_messages` VALUES ('100', '27', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-16 16:02:50');
INSERT INTO `conversation_messages` VALUES ('101', '27', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-16 16:05:50');
INSERT INTO `conversation_messages` VALUES ('102', '27', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-10-16 16:08:50');
INSERT INTO `conversation_messages` VALUES ('103', '28', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-29 15:53:50');
INSERT INTO `conversation_messages` VALUES ('104', '28', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-29 15:56:50');
INSERT INTO `conversation_messages` VALUES ('105', '29', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-08 15:53:50');
INSERT INTO `conversation_messages` VALUES ('106', '29', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-08 15:56:50');
INSERT INTO `conversation_messages` VALUES ('107', '29', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-08 15:59:50');
INSERT INTO `conversation_messages` VALUES ('108', '29', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-08 16:02:50');
INSERT INTO `conversation_messages` VALUES ('109', '30', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-06 15:53:50');
INSERT INTO `conversation_messages` VALUES ('110', '30', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-06 15:56:50');
INSERT INTO `conversation_messages` VALUES ('111', '30', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-06 15:59:50');
INSERT INTO `conversation_messages` VALUES ('112', '31', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-22 15:53:50');
INSERT INTO `conversation_messages` VALUES ('113', '31', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-22 15:56:50');
INSERT INTO `conversation_messages` VALUES ('114', '32', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-25 15:53:50');
INSERT INTO `conversation_messages` VALUES ('115', '32', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-25 15:56:50');
INSERT INTO `conversation_messages` VALUES ('116', '33', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-23 15:53:50');
INSERT INTO `conversation_messages` VALUES ('117', '33', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-23 15:56:50');
INSERT INTO `conversation_messages` VALUES ('118', '33', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-23 15:59:50');
INSERT INTO `conversation_messages` VALUES ('119', '33', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-23 16:02:50');
INSERT INTO `conversation_messages` VALUES ('120', '34', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-23 15:53:50');
INSERT INTO `conversation_messages` VALUES ('121', '34', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-23 15:56:50');
INSERT INTO `conversation_messages` VALUES ('122', '34', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-23 15:59:50');
INSERT INTO `conversation_messages` VALUES ('123', '34', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-23 16:02:50');
INSERT INTO `conversation_messages` VALUES ('124', '34', 'customer', '用户', '这是第5条消息内容', 'text', '2026-09-23 16:05:50');
INSERT INTO `conversation_messages` VALUES ('125', '34', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-09-23 16:08:50');
INSERT INTO `conversation_messages` VALUES ('126', '35', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-13 15:53:50');
INSERT INTO `conversation_messages` VALUES ('127', '35', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-13 15:56:50');
INSERT INTO `conversation_messages` VALUES ('128', '36', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-10 15:53:50');
INSERT INTO `conversation_messages` VALUES ('129', '36', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-10 15:56:50');
INSERT INTO `conversation_messages` VALUES ('130', '37', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-19 15:53:50');
INSERT INTO `conversation_messages` VALUES ('131', '37', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-19 15:56:50');
INSERT INTO `conversation_messages` VALUES ('132', '37', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-19 15:59:50');
INSERT INTO `conversation_messages` VALUES ('133', '37', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-19 16:02:50');
INSERT INTO `conversation_messages` VALUES ('134', '37', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-19 16:05:50');
INSERT INTO `conversation_messages` VALUES ('135', '37', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-10-19 16:08:50');
INSERT INTO `conversation_messages` VALUES ('136', '38', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-16 15:53:50');
INSERT INTO `conversation_messages` VALUES ('137', '38', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-16 15:56:50');
INSERT INTO `conversation_messages` VALUES ('138', '39', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-29 15:53:50');
INSERT INTO `conversation_messages` VALUES ('139', '39', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-29 15:56:50');
INSERT INTO `conversation_messages` VALUES ('140', '39', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-29 15:59:50');
INSERT INTO `conversation_messages` VALUES ('141', '39', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-29 16:02:50');
INSERT INTO `conversation_messages` VALUES ('142', '39', 'customer', '用户', '这是第5条消息内容', 'text', '2026-09-29 16:05:50');
INSERT INTO `conversation_messages` VALUES ('143', '40', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-03 15:53:50');
INSERT INTO `conversation_messages` VALUES ('144', '40', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-03 15:56:50');
INSERT INTO `conversation_messages` VALUES ('145', '41', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-12 15:53:50');
INSERT INTO `conversation_messages` VALUES ('146', '41', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-12 15:56:50');
INSERT INTO `conversation_messages` VALUES ('147', '41', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-12 15:59:50');
INSERT INTO `conversation_messages` VALUES ('148', '41', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-12 16:02:50');
INSERT INTO `conversation_messages` VALUES ('149', '41', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-12 16:05:50');
INSERT INTO `conversation_messages` VALUES ('150', '41', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-10-12 16:08:50');
INSERT INTO `conversation_messages` VALUES ('151', '42', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-04 15:53:50');
INSERT INTO `conversation_messages` VALUES ('152', '42', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-04 15:56:50');
INSERT INTO `conversation_messages` VALUES ('153', '43', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-22 15:53:50');
INSERT INTO `conversation_messages` VALUES ('154', '43', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-22 15:56:50');
INSERT INTO `conversation_messages` VALUES ('155', '44', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-24 15:53:50');
INSERT INTO `conversation_messages` VALUES ('156', '44', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-24 15:56:50');
INSERT INTO `conversation_messages` VALUES ('157', '44', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-24 15:59:50');
INSERT INTO `conversation_messages` VALUES ('158', '44', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-24 16:02:50');
INSERT INTO `conversation_messages` VALUES ('159', '44', 'customer', '用户', '这是第5条消息内容', 'text', '2026-09-24 16:05:50');
INSERT INTO `conversation_messages` VALUES ('160', '45', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-15 15:53:50');
INSERT INTO `conversation_messages` VALUES ('161', '45', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-15 15:56:50');
INSERT INTO `conversation_messages` VALUES ('162', '45', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-15 15:59:50');
INSERT INTO `conversation_messages` VALUES ('163', '45', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-15 16:02:50');
INSERT INTO `conversation_messages` VALUES ('164', '45', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-15 16:05:50');
INSERT INTO `conversation_messages` VALUES ('165', '46', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-26 15:53:50');
INSERT INTO `conversation_messages` VALUES ('166', '46', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-26 15:56:50');
INSERT INTO `conversation_messages` VALUES ('167', '47', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-26 15:53:50');
INSERT INTO `conversation_messages` VALUES ('168', '47', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-26 15:56:50');
INSERT INTO `conversation_messages` VALUES ('169', '48', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-03 15:53:50');
INSERT INTO `conversation_messages` VALUES ('170', '48', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-03 15:56:50');
INSERT INTO `conversation_messages` VALUES ('171', '48', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-03 15:59:50');
INSERT INTO `conversation_messages` VALUES ('172', '48', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-03 16:02:50');
INSERT INTO `conversation_messages` VALUES ('173', '48', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-03 16:05:50');
INSERT INTO `conversation_messages` VALUES ('174', '48', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-10-03 16:08:50');
INSERT INTO `conversation_messages` VALUES ('175', '49', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-29 15:53:50');
INSERT INTO `conversation_messages` VALUES ('176', '49', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-29 15:56:50');
INSERT INTO `conversation_messages` VALUES ('177', '50', 'customer', '用户', '这是第1条消息内容', 'text', '2026-09-26 15:53:50');
INSERT INTO `conversation_messages` VALUES ('178', '50', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-09-26 15:56:50');
INSERT INTO `conversation_messages` VALUES ('179', '50', 'customer', '用户', '这是第3条消息内容', 'text', '2026-09-26 15:59:50');
INSERT INTO `conversation_messages` VALUES ('180', '50', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-09-26 16:02:50');
INSERT INTO `conversation_messages` VALUES ('181', '51', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-08 15:53:50');
INSERT INTO `conversation_messages` VALUES ('182', '51', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-08 15:56:50');
INSERT INTO `conversation_messages` VALUES ('183', '52', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-22 15:53:50');
INSERT INTO `conversation_messages` VALUES ('184', '52', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-22 15:56:50');
INSERT INTO `conversation_messages` VALUES ('185', '53', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-12 15:53:50');
INSERT INTO `conversation_messages` VALUES ('186', '53', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-12 15:56:50');
INSERT INTO `conversation_messages` VALUES ('187', '53', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-12 15:59:50');
INSERT INTO `conversation_messages` VALUES ('188', '53', 'agent', '客服小王', '这是第4条消息内容', 'text', '2026-10-12 16:02:50');
INSERT INTO `conversation_messages` VALUES ('189', '53', 'customer', '用户', '这是第5条消息内容', 'text', '2026-10-12 16:05:50');
INSERT INTO `conversation_messages` VALUES ('190', '53', 'agent', '客服小王', '这是第6条消息内容', 'text', '2026-10-12 16:08:50');
INSERT INTO `conversation_messages` VALUES ('191', '54', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-12 15:53:50');
INSERT INTO `conversation_messages` VALUES ('192', '54', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-12 15:56:50');
INSERT INTO `conversation_messages` VALUES ('193', '54', 'customer', '用户', '这是第3条消息内容', 'text', '2026-10-12 15:59:50');
INSERT INTO `conversation_messages` VALUES ('194', '55', 'customer', '用户', '这是第1条消息内容', 'text', '2026-10-09 15:53:50');
INSERT INTO `conversation_messages` VALUES ('195', '55', 'agent', '客服小王', '这是第2条消息内容', 'text', '2026-10-09 15:56:50');

-- ----------------------------
-- Table structure for customer_conversations
-- ----------------------------
DROP TABLE IF EXISTS `customer_conversations`;
CREATE TABLE `customer_conversations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `conversation_no` varchar(50) NOT NULL COMMENT '对话编号',
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `agent_type` varchar(20) NOT NULL COMMENT 'Agent类型：presales/aftersales/techsupport',
  `topic` varchar(100) NOT NULL COMMENT '对话主题',
  `status` enum('active','closed','transferred') DEFAULT 'active' COMMENT '对话状态',
  `satisfaction_rating` tinyint(4) DEFAULT NULL COMMENT '满意度评分：1-5',
  `message_count` int(11) DEFAULT '0' COMMENT '消息数量',
  `started_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  `ended_at` timestamp NULL DEFAULT NULL COMMENT '结束时间',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_conversation_no` (`conversation_no`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_agent_type` (`agent_type`),
  KEY `idx_started_at` (`started_at`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=56 DEFAULT CHARSET=utf8mb4 COMMENT='客服对话记录表';

-- ----------------------------
-- Records of customer_conversations
-- ----------------------------
INSERT INTO `customer_conversations` VALUES ('1', 'CONV20261023100000', '1', 'techsupport', '维修服务', 'closed', '3', '2', '2026-10-21 09:53:50', '2026-10-21 10:10:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('2', 'CONV20261023100001', '3', 'presales', '商品咨询', 'closed', '4', '5', '2026-10-13 21:53:50', '2026-10-13 22:28:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('3', 'CONV20261023100002', '12', 'presales', '库存查询', 'closed', '5', '6', '2026-10-21 11:53:50', '2026-10-21 12:18:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('4', 'CONV20261023100003', '11', 'aftersales', '投诉建议', 'closed', '5', '4', '2026-10-18 17:53:50', '2026-10-18 18:28:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('5', 'CONV20261023100004', '2', 'techsupport', '技术支持', 'closed', '3', '2', '2026-09-26 15:53:50', '2026-09-26 16:16:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('6', 'CONV20261023100005', '15', 'aftersales', '投诉建议', 'closed', '3', '4', '2026-09-25 00:53:50', '2026-09-25 01:24:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('7', 'CONV20261023100006', '12', 'presales', '优惠活动', 'closed', '5', '3', '2026-10-12 02:53:50', '2026-10-12 03:20:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('8', 'CONV20261023100007', '9', 'presales', '库存查询', 'active', null, '3', '2026-10-19 01:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('9', 'CONV20261023100008', '12', 'techsupport', '安装指导', 'transferred', null, '2', '2026-09-28 01:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('10', 'CONV20261023100009', '15', 'presales', '尺码推荐', 'closed', '5', '6', '2026-10-07 19:53:50', '2026-10-07 20:21:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('11', 'CONV20261023100010', '26', 'presales', '商品对比', 'closed', '5', '3', '2026-10-17 03:53:50', '2026-10-17 04:01:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('12', 'CONV20261023100011', '12', 'presales', '优惠活动', 'closed', '5', '5', '2026-10-16 11:53:50', '2026-10-16 12:24:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('13', 'CONV20261023100012', '29', 'aftersales', '退货申请', 'active', null, '3', '2026-10-02 10:53:50', null, '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('14', 'CONV20261023100013', '3', 'presales', '尺码推荐', 'closed', '5', '2', '2026-10-13 23:53:50', '2026-10-14 00:23:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('15', 'CONV20261023100014', '9', 'aftersales', '换货处理', 'closed', '3', '2', '2026-09-24 06:53:50', '2026-09-24 07:01:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('16', 'CONV20261023100015', '31', 'presales', '尺码推荐', 'active', null, '5', '2026-09-24 19:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('17', 'CONV20261023100016', '5', 'presales', '库存查询', 'transferred', null, '4', '2026-10-06 14:53:50', null, '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('18', 'CONV20261023100017', '2', 'techsupport', '故障排查', 'closed', '5', '3', '2026-10-19 03:53:50', '2026-10-19 04:16:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('19', 'CONV20261023100018', '29', 'aftersales', '退款进度', 'closed', '3', '4', '2026-10-03 16:53:50', '2026-10-03 17:33:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('20', 'CONV20261023100019', '19', 'techsupport', '故障排查', 'closed', '4', '4', '2026-10-07 17:53:50', '2026-10-07 18:05:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('21', 'CONV20261023100020', '27', 'presales', '库存查询', 'closed', '4', '4', '2026-10-21 04:53:50', '2026-10-21 05:46:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('22', 'CONV20261023100021', '30', 'presales', '商品咨询', 'closed', '5', '4', '2026-10-23 05:53:50', '2026-10-23 06:09:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('23', 'CONV20261023100022', '5', 'aftersales', '退款进度', 'closed', '3', '2', '2026-09-28 17:53:50', '2026-09-28 18:43:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('24', 'CONV20261023100023', '28', 'techsupport', '故障排查', 'closed', '4', '5', '2026-09-22 18:53:50', '2026-09-22 19:22:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('25', 'CONV20261023100024', '3', 'aftersales', '退款进度', 'closed', '4', '6', '2026-10-09 00:53:50', '2026-10-09 01:12:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('26', 'CONV20261023100025', '17', 'presales', '商品咨询', 'closed', '3', '3', '2026-10-19 17:53:50', '2026-10-19 18:49:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('27', 'CONV20261023100026', '31', 'presales', '尺码推荐', 'closed', '4', '6', '2026-10-07 06:53:50', '2026-10-07 07:02:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('28', 'CONV20261023100027', '23', 'aftersales', '投诉建议', 'closed', '3', '2', '2026-09-28 14:53:50', '2026-09-28 15:35:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('29', 'CONV20261023100028', '27', 'aftersales', '换货处理', 'transferred', null, '4', '2026-09-30 14:53:50', null, '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('30', 'CONV20261023100029', '9', 'techsupport', '故障排查', 'closed', '3', '3', '2026-10-16 07:53:50', '2026-10-16 08:01:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('31', 'CONV20261023100030', '24', 'techsupport', '技术支持', 'closed', '5', '2', '2026-10-12 13:53:50', '2026-10-12 14:27:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('32', 'CONV20261023100031', '23', 'aftersales', '退款进度', 'active', null, '2', '2026-10-10 19:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('33', 'CONV20261023100032', '26', 'aftersales', '退款进度', 'active', null, '4', '2026-10-17 05:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('34', 'CONV20261023100033', '15', 'aftersales', '退款进度', 'closed', '4', '6', '2026-10-20 19:53:50', '2026-10-20 20:00:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('35', 'CONV20261023100034', '5', 'aftersales', '换货处理', 'closed', '3', '2', '2026-09-26 12:53:50', '2026-09-26 13:20:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('36', 'CONV20261023100035', '1', 'techsupport', '使用问题', 'closed', '3', '2', '2026-10-08 18:53:50', '2026-10-08 19:33:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('37', 'CONV20261023100036', '15', 'aftersales', '退款进度', 'closed', '3', '6', '2026-10-13 12:53:50', '2026-10-13 13:16:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('38', 'CONV20261023100037', '4', 'techsupport', '故障排查', 'closed', '4', '2', '2026-10-11 20:53:50', '2026-10-11 21:24:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('39', 'CONV20261023100038', '18', 'aftersales', '投诉建议', 'closed', '5', '5', '2026-09-29 05:53:50', '2026-09-29 06:33:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('40', 'CONV20261023100039', '9', 'aftersales', '投诉建议', 'closed', '3', '2', '2026-10-04 18:53:50', '2026-10-04 19:13:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('41', 'CONV20261023100040', '1', 'presales', '商品对比', 'closed', '4', '6', '2026-09-23 16:53:50', '2026-09-23 17:16:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('42', 'CONV20261023100041', '25', 'presales', '尺码推荐', 'closed', '5', '2', '2026-10-15 16:53:50', '2026-10-15 17:02:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('43', 'CONV20261023100042', '12', 'aftersales', '退款进度', 'closed', '3', '2', '2026-09-24 00:53:50', '2026-09-24 01:47:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('44', 'CONV20261023100043', '27', 'techsupport', '安装指导', 'closed', '4', '5', '2026-09-30 07:53:50', '2026-09-30 08:14:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('45', 'CONV20261023100044', '16', 'presales', '商品对比', 'closed', '4', '5', '2026-10-10 15:53:50', '2026-10-10 16:29:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('46', 'CONV20261023100045', '27', 'presales', '库存查询', 'active', null, '2', '2026-10-17 16:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('47', 'CONV20261023100046', '30', 'presales', '库存查询', 'closed', '3', '2', '2026-10-13 09:53:50', '2026-10-13 10:40:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('48', 'CONV20261023100047', '29', 'aftersales', '质量问题', 'closed', '4', '6', '2026-09-29 03:53:50', '2026-09-29 04:14:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('49', 'CONV20261023100048', '27', 'presales', '优惠活动', 'transferred', null, '2', '2026-10-21 08:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('50', 'CONV20261023100049', '23', 'presales', '商品对比', 'closed', '5', '4', '2026-09-23 00:53:50', '2026-09-23 01:47:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('51', 'CONV20261023100050', '20', 'presales', '商品咨询', 'closed', '3', '2', '2026-10-16 07:53:50', '2026-10-16 08:06:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('52', 'CONV20261023100051', '3', 'aftersales', '退货申请', 'closed', '4', '2', '2026-10-21 07:53:50', '2026-10-21 08:18:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `customer_conversations` VALUES ('53', 'CONV20261023100052', '9', 'aftersales', '质量问题', 'transferred', null, '6', '2026-10-01 09:53:50', null, '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('54', 'CONV20261023100053', '2', 'presales', '库存查询', 'closed', '4', '3', '2026-10-09 17:53:50', '2026-10-09 18:46:50', '2026-10-23 15:53:50', '2026-10-23 17:15:11');
INSERT INTO `customer_conversations` VALUES ('55', 'CONV20261023100054', '14', 'aftersales', '质量问题', 'closed', '4', '2', '2026-10-17 12:53:50', '2026-10-17 13:51:50', '2026-10-23 15:53:50', '2026-10-23 15:53:50');

-- ----------------------------
-- Table structure for logistics_nodes
-- ----------------------------
DROP TABLE IF EXISTS `logistics_nodes`;
CREATE TABLE `logistics_nodes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `logistics_id` int(11) NOT NULL COMMENT '物流ID',
  `node_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '节点时间',
  `location` varchar(200) DEFAULT NULL COMMENT '位置',
  `description` varchar(500) NOT NULL COMMENT '描述',
  `status` enum('created','picked_up','in_transit','out_for_delivery','delivered','exception') NOT NULL COMMENT '节点状态',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_logistics_id` (`logistics_id`),
  KEY `idx_node_time` (`node_time`),
  KEY `idx_status` (`status`),
  CONSTRAINT `logistics_nodes_ibfk_1` FOREIGN KEY (`logistics_id`) REFERENCES `logistics_tracking` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=219 DEFAULT CHARSET=utf8mb4 COMMENT='物流节点表';

-- ----------------------------
-- Records of logistics_nodes
-- ----------------------------
INSERT INTO `logistics_nodes` VALUES ('1', '1', '2026-10-18 15:54:07', '成都转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('2', '1', '2026-10-19 00:54:07', '南京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('3', '1', '2026-10-19 09:54:07', '西安转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('4', '1', '2026-10-19 09:54:07', '深圳转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('5', '1', '2026-10-19 15:54:07', '北京转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('6', '2', '2026-10-19 15:54:07', '广州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('7', '2', '2026-10-20 03:54:07', '成都转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('8', '2', '2026-10-20 07:54:07', '杭州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('9', '2', '2026-10-21 00:54:07', '重庆转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('10', '3', '2026-10-19 15:54:07', '重庆转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('11', '3', '2026-10-20 02:54:07', '西安转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('12', '3', '2026-10-20 15:54:07', '成都转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('13', '4', '2026-10-18 15:54:07', '杭州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('14', '4', '2026-10-18 21:54:07', '武汉转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('15', '4', '2026-10-19 13:54:07', '西安转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('16', '4', '2026-10-19 21:54:07', '武汉转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('17', '4', '2026-10-20 15:54:07', '广州转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('18', '5', '2026-10-18 15:54:07', '西安转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('19', '5', '2026-10-18 20:54:07', '北京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('20', '5', '2026-10-19 07:54:07', '北京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('21', '5', '2026-10-19 12:54:07', '深圳转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('22', '5', '2026-10-19 15:54:07', '杭州转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('23', '6', '2026-10-18 15:54:07', '广州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('24', '6', '2026-10-18 22:54:07', '西安转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('25', '6', '2026-10-19 15:54:07', '上海转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('26', '7', '2026-10-22 15:54:07', '西安转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('27', '7', '2026-10-23 01:54:07', '武汉转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('28', '7', '2026-10-22 23:54:07', '成都转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('29', '7', '2026-10-23 21:54:07', '重庆转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('30', '8', '2026-10-20 15:54:07', '成都转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('31', '8', '2026-10-20 19:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('32', '8', '2026-10-21 01:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('33', '8', '2026-10-21 12:54:07', '武汉转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('34', '8', '2026-10-21 23:54:07', '重庆转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('35', '9', '2026-10-19 15:54:07', '上海转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('36', '9', '2026-10-19 20:54:07', '武汉转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('37', '9', '2026-10-20 01:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('38', '9', '2026-10-20 12:54:07', '上海转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('39', '9', '2026-10-20 23:54:07', '深圳转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('40', '9', '2026-10-21 07:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('41', '10', '2026-10-22 15:54:07', '南京转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('42', '10', '2026-10-22 23:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('43', '10', '2026-10-22 23:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('44', '10', '2026-10-23 18:54:07', '杭州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('45', '10', '2026-10-23 07:54:07', '广州转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('46', '10', '2026-10-24 22:54:07', '成都转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('47', '11', '2026-10-22 15:54:07', '杭州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('48', '11', '2026-10-22 19:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('49', '11', '2026-10-22 23:54:07', '重庆转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('50', '11', '2026-10-23 09:54:07', '武汉转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('51', '11', '2026-10-23 15:54:07', '上海转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('52', '11', '2026-10-24 22:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('53', '12', '2026-10-22 15:54:07', '南京转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('54', '12', '2026-10-23 02:54:07', '武汉转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('55', '12', '2026-10-23 13:54:07', '上海转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('56', '12', '2026-10-23 15:54:07', '北京转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('57', '13', '2026-10-20 15:54:07', '上海转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('58', '13', '2026-10-20 21:54:07', '南京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('59', '13', '2026-10-21 05:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('60', '13', '2026-10-21 09:54:07', '武汉转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('61', '14', '2026-10-21 15:54:07', '成都转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('62', '14', '2026-10-21 21:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('63', '14', '2026-10-22 11:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('64', '14', '2026-10-22 03:54:07', '重庆转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('65', '14', '2026-10-23 11:54:07', '深圳转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('66', '14', '2026-10-22 11:54:07', '武汉转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('67', '15', '2026-10-21 15:54:07', '成都转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('68', '15', '2026-10-22 03:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('69', '15', '2026-10-22 05:54:07', '北京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('70', '15', '2026-10-22 21:54:07', '上海转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('71', '15', '2026-10-22 07:54:07', '重庆转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('72', '16', '2026-10-19 15:54:07', '北京转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('73', '16', '2026-10-19 20:54:07', '杭州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('74', '16', '2026-10-20 05:54:07', '武汉转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('75', '17', '2026-10-22 15:54:07', '西安转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('76', '17', '2026-10-23 00:54:07', '成都转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('77', '17', '2026-10-22 23:54:07', '杭州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('78', '17', '2026-10-23 12:54:07', '西安转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('79', '17', '2026-10-24 07:54:07', '上海转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('80', '17', '2026-10-25 03:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('81', '18', '2026-10-21 15:54:07', '成都转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('82', '18', '2026-10-21 22:54:07', '杭州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('83', '18', '2026-10-22 03:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('84', '18', '2026-10-22 03:54:07', '北京转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('85', '18', '2026-10-23 07:54:07', '成都转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('86', '19', '2026-10-19 15:54:07', '武汉转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('87', '19', '2026-10-20 00:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('88', '19', '2026-10-20 09:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('89', '19', '2026-10-20 18:54:07', '上海转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('90', '19', '2026-10-21 11:54:07', '武汉转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('91', '20', '2026-10-21 15:54:07', '上海转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('92', '20', '2026-10-21 22:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('93', '20', '2026-10-22 01:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('94', '21', '2026-10-19 15:54:07', '重庆转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('95', '21', '2026-10-19 20:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('96', '21', '2026-10-20 13:54:07', '深圳转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('97', '21', '2026-10-20 06:54:07', '西安转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('98', '21', '2026-10-21 15:54:07', '深圳转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('99', '21', '2026-10-21 07:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('100', '22', '2026-10-18 15:54:07', '北京转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('101', '22', '2026-10-19 01:54:07', '武汉转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('102', '22', '2026-10-19 07:54:07', '深圳转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('103', '22', '2026-10-19 03:54:07', '武汉转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('104', '22', '2026-10-20 07:54:07', '重庆转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('105', '23', '2026-10-21 15:54:07', '上海转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('106', '23', '2026-10-21 22:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('107', '23', '2026-10-22 09:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('108', '23', '2026-10-22 09:54:07', '北京转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('109', '23', '2026-10-23 15:54:07', '重庆转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('110', '23', '2026-10-22 11:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('111', '24', '2026-10-22 15:54:07', '广州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('112', '24', '2026-10-22 21:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('113', '24', '2026-10-22 23:54:07', '杭州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('114', '24', '2026-10-23 21:54:07', '上海转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('115', '24', '2026-10-23 11:54:07', '武汉转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('116', '25', '2026-10-21 15:54:07', '西安转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('117', '25', '2026-10-21 22:54:07', '成都转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('118', '25', '2026-10-22 07:54:07', '重庆转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('119', '25', '2026-10-22 06:54:07', '杭州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('120', '26', '2026-10-18 15:54:07', '上海转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('121', '26', '2026-10-19 02:54:07', '成都转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('122', '26', '2026-10-19 09:54:07', '杭州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('123', '26', '2026-10-19 18:54:07', '深圳转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('124', '26', '2026-10-20 07:54:07', '杭州转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('125', '27', '2026-10-21 15:54:07', '南京转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('126', '27', '2026-10-21 19:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('127', '27', '2026-10-22 13:54:07', '武汉转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('128', '28', '2026-10-21 15:54:07', '武汉转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('129', '28', '2026-10-21 20:54:07', '深圳转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('130', '28', '2026-10-22 05:54:07', '西安转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('131', '28', '2026-10-22 03:54:07', '北京转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('132', '28', '2026-10-23 11:54:07', '深圳转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('133', '28', '2026-10-23 22:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('134', '29', '2026-10-18 15:54:07', '成都转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('135', '29', '2026-10-19 01:54:07', '武汉转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('136', '29', '2026-10-19 11:54:07', '上海转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('137', '29', '2026-10-19 09:54:07', '上海转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('138', '29', '2026-10-20 11:54:07', '西安转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('139', '29', '2026-10-20 07:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('140', '30', '2026-10-19 15:54:07', '杭州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('141', '30', '2026-10-19 19:54:07', '成都转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('142', '30', '2026-10-20 05:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('143', '31', '2026-10-18 15:54:07', '重庆转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('144', '31', '2026-10-18 22:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('145', '31', '2026-10-19 03:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('146', '32', '2026-10-18 15:54:07', '上海转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('147', '32', '2026-10-18 23:54:07', '北京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('148', '32', '2026-10-19 13:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('149', '32', '2026-10-19 15:54:07', '杭州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('150', '32', '2026-10-19 15:54:07', '西安转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('151', '33', '2026-10-22 15:54:07', '成都转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('152', '33', '2026-10-23 00:54:07', '武汉转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('153', '33', '2026-10-23 13:54:07', '深圳转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('154', '33', '2026-10-23 12:54:07', '成都转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('155', '33', '2026-10-23 07:54:07', '深圳转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('156', '34', '2026-10-18 15:54:07', '杭州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('157', '34', '2026-10-19 01:54:07', '西安转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('158', '34', '2026-10-19 11:54:07', '成都转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('159', '34', '2026-10-19 21:54:07', '杭州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('160', '34', '2026-10-20 11:54:07', '武汉转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('161', '34', '2026-10-20 17:54:07', '重庆转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('162', '35', '2026-10-19 15:54:07', '广州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('163', '35', '2026-10-19 20:54:07', '北京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('164', '35', '2026-10-20 15:54:07', '深圳转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('165', '35', '2026-10-20 06:54:07', '深圳转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('166', '35', '2026-10-20 19:54:07', '上海转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('167', '35', '2026-10-20 21:54:07', '杭州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('168', '36', '2026-10-22 15:54:07', '北京转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('169', '36', '2026-10-22 19:54:07', '南京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('170', '36', '2026-10-23 07:54:07', '杭州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('171', '36', '2026-10-23 03:54:07', '广州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('172', '36', '2026-10-23 19:54:07', '杭州转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('173', '36', '2026-10-23 16:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('174', '37', '2026-10-19 15:54:07', '深圳转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('175', '37', '2026-10-19 19:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('176', '37', '2026-10-20 07:54:07', '南京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('177', '37', '2026-10-20 03:54:07', '广州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('178', '38', '2026-10-19 15:54:07', '广州转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('179', '38', '2026-10-19 21:54:07', '西安转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('180', '38', '2026-10-20 11:54:07', '武汉转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('181', '39', '2026-10-20 15:54:07', '深圳转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('182', '39', '2026-10-21 02:54:07', '杭州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('183', '39', '2026-10-21 07:54:07', '重庆转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('184', '39', '2026-10-21 18:54:07', '南京转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('185', '39', '2026-10-21 19:54:07', '南京转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('186', '39', '2026-10-22 17:54:07', '上海转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('187', '40', '2026-10-22 15:54:07', '武汉转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('188', '40', '2026-10-23 02:54:07', '成都转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('189', '40', '2026-10-23 11:54:07', '上海转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('190', '41', '2026-10-19 15:54:07', '重庆转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('191', '41', '2026-10-20 03:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('192', '41', '2026-10-20 07:54:07', '西安转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('193', '42', '2026-10-22 15:54:07', '上海转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('194', '42', '2026-10-23 02:54:07', '北京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('195', '42', '2026-10-23 13:54:07', '杭州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('196', '42', '2026-10-23 12:54:07', '广州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('197', '42', '2026-10-24 03:54:07', '南京转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('198', '43', '2026-10-20 15:54:07', '深圳转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('199', '43', '2026-10-20 21:54:07', '深圳转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('200', '43', '2026-10-21 09:54:07', '北京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('201', '44', '2026-10-22 15:54:07', '西安转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('202', '44', '2026-10-23 02:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('203', '44', '2026-10-22 23:54:07', '北京转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('204', '45', '2026-10-18 15:54:07', '南京转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('205', '45', '2026-10-18 20:54:07', '广州转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('206', '45', '2026-10-18 23:54:07', '重庆转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('207', '45', '2026-10-19 12:54:07', '广州转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('208', '45', '2026-10-19 11:54:07', '上海转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('209', '45', '2026-10-19 21:54:07', '成都转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('210', '46', '2026-10-22 15:54:07', '西安转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('211', '46', '2026-10-22 21:54:07', '南京转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('212', '46', '2026-10-22 23:54:07', '上海转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('213', '46', '2026-10-23 03:54:07', '西安转运中心', '派件中', 'out_for_delivery', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('214', '46', '2026-10-23 07:54:07', '广州转运中心', '已签收', 'delivered', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('215', '46', '2026-10-23 21:54:07', '广州转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('216', '47', '2026-10-18 15:54:07', '深圳转运中心', '已发货', 'created', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('217', '47', '2026-10-18 21:54:07', '重庆转运中心', '已揽收', 'picked_up', '2026-10-23 15:54:07');
INSERT INTO `logistics_nodes` VALUES ('218', '47', '2026-10-19 11:54:07', '上海转运中心', '运输中', 'in_transit', '2026-10-23 15:54:07');

-- ----------------------------
-- Table structure for logistics_tracking
-- ----------------------------
DROP TABLE IF EXISTS `logistics_tracking`;
CREATE TABLE `logistics_tracking` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) NOT NULL COMMENT '订单ID',
  `logistics_company` varchar(50) NOT NULL COMMENT '物流公司',
  `tracking_number` varchar(100) NOT NULL COMMENT '物流单号',
  `status` enum('pending','in_transit','delivered','exception') DEFAULT 'pending' COMMENT '物流状态',
  `estimated_delivery` date DEFAULT NULL COMMENT '预计送达日期',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_id` (`order_id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_tracking_number` (`tracking_number`),
  KEY `idx_status` (`status`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `logistics_tracking_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COMMENT='物流跟踪信息表';

-- ----------------------------
-- Records of logistics_tracking
-- ----------------------------
INSERT INTO `logistics_tracking` VALUES ('1', '30', '中通快递', '377967241487', 'delivered', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('2', '5', '中通快递', '822843772058', 'pending', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('3', '32', '韵达快递', '090696378850', 'in_transit', '2026-10-28', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('4', '63', '申通快递', '212895472595', 'in_transit', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('5', '36', '申通快递', '698442727298', 'delivered', '2026-10-27', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('6', '6', '顺丰速运', '462924448900', 'delivered', '2026-10-28', '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `logistics_tracking` VALUES ('7', '11', '圆通速递', '897553200457', 'delivered', '2026-10-27', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('8', '44', '韵达快递', '711002044538', 'in_transit', '2026-10-25', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('9', '55', '顺丰速运', '732061214683', 'delivered', '2026-10-30', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('10', '59', '中通快递', '801752386464', 'delivered', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('11', '41', '申通快递', '908017895994', 'delivered', '2026-10-25', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('12', '24', '中通快递', '238011413921', 'in_transit', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('13', '13', '申通快递', '548239762446', 'delivered', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('14', '33', '申通快递', '056681735069', 'in_transit', '2026-10-30', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('15', '31', '圆通速递', '330285449858', 'in_transit', '2026-10-30', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('16', '19', '申通快递', '156190771649', 'delivered', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('17', '8', '顺丰速运', '145590307917', 'delivered', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('18', '56', '中通快递', '638981598075', 'delivered', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('19', '42', '顺丰速运', '506486092045', 'delivered', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('20', '45', '中通快递', '231093913775', 'pending', '2026-10-27', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('21', '38', '韵达快递', '626587279352', 'delivered', '2026-10-28', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('22', '43', '圆通速递', '349313312107', 'delivered', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('23', '25', '中通快递', '597493780064', 'delivered', '2026-10-28', '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `logistics_tracking` VALUES ('24', '46', '中通快递', '727006662577', 'in_transit', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('25', '15', '顺丰速运', '275005033407', 'delivered', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('26', '35', '中通快递', '242272903069', 'delivered', '2026-10-25', '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `logistics_tracking` VALUES ('27', '29', '圆通速递', '924536796580', 'delivered', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `logistics_tracking` VALUES ('28', '26', '顺丰速运', '963477850468', 'in_transit', '2026-10-30', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('29', '12', '韵达快递', '943449895855', 'in_transit', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('30', '51', '申通快递', '452131261939', 'delivered', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `logistics_tracking` VALUES ('31', '52', '圆通速递', '501332622226', 'in_transit', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('32', '20', '申通快递', '766117315015', 'delivered', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('33', '14', '申通快递', '785646550353', 'delivered', '2026-10-27', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('34', '27', '顺丰速运', '419735791425', 'delivered', '2026-10-27', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('35', '17', '圆通速递', '697457696970', 'pending', '2026-10-30', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('36', '16', '韵达快递', '674128374704', 'pending', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('37', '50', '中通快递', '290188414137', 'delivered', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('38', '2', '圆通速递', '367321809481', 'delivered', '2026-10-26', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('39', '58', '顺丰速运', '889531793416', 'delivered', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `logistics_tracking` VALUES ('40', '53', '中通快递', '752333330153', 'delivered', '2026-10-25', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('41', '62', '申通快递', '637602599773', 'delivered', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `logistics_tracking` VALUES ('42', '47', '韵达快递', '613293694705', 'in_transit', '2026-10-28', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('43', '61', '申通快递', '815433719623', 'pending', '2026-10-29', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('44', '22', '中通快递', '236939715986', 'delivered', '2026-10-30', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('45', '1', '韵达快递', '272980956247', 'pending', '2026-10-25', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('46', '60', '申通快递', '975809728266', 'delivered', '2026-10-24', '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `logistics_tracking` VALUES ('47', '37', '圆通速递', '037541075693', 'delivered', '2026-10-25', '2026-10-23 15:54:07', '2026-10-23 17:15:11');

-- ----------------------------
-- Table structure for messages
-- ----------------------------
DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `conversation_id` int(11) NOT NULL COMMENT '会话 ID',
  `role` varchar(20) NOT NULL COMMENT '角色：user/assistant/system',
  `content` text NOT NULL COMMENT '消息内容',
  `sources` json DEFAULT NULL COMMENT '引用来源（assistant 消息）',
  `agent_type` varchar(50) DEFAULT NULL COMMENT '处理的 Agent 类型',
  `tool_calls` json DEFAULT NULL COMMENT '工具调用记录',
  `tokens_used` int(11) DEFAULT NULL COMMENT '使用的 token 数',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_conversation_id` (`conversation_id`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COMMENT='对话消息表';

-- ----------------------------
-- Records of messages
-- ----------------------------
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('1', '1', 'user', 'Hello, I want to buy a phone', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('2', '1', 'assistant', 'Sure, I can help you!', 'null', 'presales', 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('3', '2', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('4', '3', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('5', '4', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('6', '5', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('7', '6', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('8', '6', 'assistant', '如果预算在 ¥2000-3000，推荐 **Redmi K70 Pro（¥2999）**，信息中称它为“性价比之王”，比较适合学生党日常学习使用。\n\n如果更看重游戏性能，也可以考虑 **Realme GT Neo6（¥1999）**。建议根据专业需求选择，不必盲目追求旗舰，够用就好。', '[{\"score\": 0.7533851861953735, \"document\": \"产品FAQ-售前咨询.md\", \"knowledge_base\": \"产品知识库\"}]', '售前 Agent', 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('9', '6', 'user', '如果是手机屏幕有问题 如何退货?', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('10', '6', 'assistant', '如果手机屏幕有问题，退货方式要分情况处理：\n\n1. **快递到货时当场发现屏幕裂痕/损坏**\n   - 请**当面拆箱验货**，发现屏幕裂痕、包装严重变形等，建议**当场拒收**并联系客服。\n   - 保留照片/视频证据。此类属于运输损坏，商家会承担责任，通常可选择**重新发货、全额退款或更换型号**。\n\n2. **签收后发现屏幕故障，怀疑质量问题**\n   - 尽快联系客服，说明屏幕问题并保留照片/视频。\n   - 客服会安排到官方售后服务中心检测；需确认属于**非人为的质量问题**。\n   - 若在**签收之日起15天内**，且检测确认存在质量问题，可按“15天质量问题退货”办理退货，通常可全额退款。\n\n3. **想走7天无理由退货**\n   - 需在签收之日起7天内申请，且商品完好、未使用、原装包装/配件/发票齐全。\n   - 注意：部分品牌已激活手机不适用7天无理由退货；屏幕问题若已使用，通常更适合按质量问题检测退货。\n\n4. **超过15天**\n   - 正常期限外无法直接退货，需提交特殊审批，可能需要扣除折旧费，具体以审批结果为准。\n\n建议您尽快准备：订单信息、屏幕问题照片/视频、检测报告（如有），联系客服协助办理。', '[{\"score\": 0.6974054574966431, \"document\": \"售后服务案例库.md\", \"knowledge_base\": \"售后知识库\"}, {\"score\": 0.6765743494033813, \"document\": \"退换货政策与流程.md\", \"knowledge_base\": \"售后知识库\"}]', '售后 Agent', 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('11', '7', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('12', '7', 'assistant', '学生党选手机，建议先明确预算和使用需求。根据常见预算，推荐如下：\n\n- **¥2000-3000**：  \n  - **Redmi K70 Pro（¥2999）**：性价比高  \n  - **Realme GT Neo6（¥1999）**：游戏性能好\n\n- **¥3000-4000**：  \n  - **iQOO 12（¥3499）**：游戏和学习兼顾  \n  - **OnePlus Ace 3 Pro（¥3499）**：性能强、续航长\n\n另外建议：根据专业需求选择（比如设计专业可能更需要好屏幕），不必盲目追求旗舰，够用就行；也可以考虑以旧换新减轻负担。如果你能告诉我预算和主要用途（学习、游戏、拍照等），我可以帮你进一步缩小范围。', '[{\"score\": 0.7533851861953735, \"document\": \"产品FAQ-售前咨询.md\", \"knowledge_base\": \"产品知识库\"}]', '售前 Agent', 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('13', '8', 'user', '如何退货？', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('14', '8', 'assistant', '您好，退货一般可按以下方式办理：\n\n**1. 选择退货方式**\n- **线上申请**：通过电话或在线发起退货申请，客服受理登记并记录退货原因，随后审核退货资格（约1-2个工作日）。\n- **线下门店**：携带商品和凭证到店申请，由店员检查商品并确认退货资格。\n\n**2. 准备退货材料**\n- 商品本身：完好、未使用，配件齐全；\n- 原装包装：外包装盒、内衬、说明书、保修卡；\n- 购买凭证：发票（电子或纸质）、购买记录截图、支付凭证；\n- 身份证明：线下退货需身份证，并核对购买人信息；\n- 如有质量问题，可准备质量问题证明、检测报告、沟通记录截图等选备材料。\n\n**3. 审核与退款**\n退货资格审核通过后，按流程办理退货。退款一般**原路退回原支付账户**，退款执行约**3-7个工作日**。\n\n具体能否退货需以退货资格审核结果为准。如您方便，也可以告诉我是在线上购买还是线下门店购买，我可以帮您进一步说明对应流程。', '[{\"score\": 0.7016509771347046, \"document\": \"退换货政策与流程.md\", \"knowledge_base\": \"售后知识库\"}]', '售后 Agent', 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('15', '9', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('16', '9', 'assistant', '如果预算在3000元左右，推荐 **Redmi K70 Pro（¥2999）**，信息中称其为“性价比之王”，比较适合学生党。\n\n如果预算更有限（约2000元），也可以考虑 **Realme GT Neo6（¥1999）**，游戏性能好。最终可根据你的预算和专业需求选择。', '[{\"score\": 0.7534159421920776, \"document\": \"产品FAQ-售前咨询.md\", \"knowledge_base\": \"产品知识库\"}]', '售前 Agent', 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('17', '10', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('18', '10', 'assistant', '如果预算在3000元左右，推荐 **Redmi K70 Pro（¥2999）**，信息中称它为“性价比之王”，比较适合学生党日常学习、娱乐使用。\n\n如果预算更低、更看重游戏性能，也可以考虑 **Realme GT Neo6（¥1999）**。建议结合你的预算和专业需求选择，不必盲目追求旗舰。', '[{\"score\": 0.7533851861953735, \"document\": \"产品FAQ-售前咨询.md\", \"knowledge_base\": \"产品知识库\"}]', '售前 Agent', 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('19', '11', 'user', '推荐一款适合学生的手机', 'null', null, 'null');
INSERT INTO `messages` (`id`, `conversation_id`, `role`, `content`, `sources`, `agent_type`, `tool_calls`) VALUES ('20', '11', 'assistant', '学生党选手机，建议先看预算和用途，够用就好，不必盲目追求旗舰。根据检索信息，可以参考：\n\n- **¥1999 左右**：**Realme GT Neo6**，游戏性能好，适合喜欢打游戏的学生。\n- **¥2999 左右**：**Redmi K70 Pro**，性价比高，适合追求综合体验的学生。\n- **¥3499 左右**：**iQOO 12**（游戏+学习兼顾）或 **OnePlus Ace 3 Pro**（性能强、续航长），适合预算稍高、对性能有要求的学生。\n\n另外，如果是设计等专业，可能需要更关注屏幕表现；也可以考虑以旧换新来减轻经济负担。\n\n如果你告诉我具体预算和主要用途（学习、游戏、拍照等），我可以帮你进一步缩小选择范围。', '[{\"score\": 0.7534681558609009, \"document\": \"产品FAQ-售前咨询.md\", \"knowledge_base\": \"产品知识库\"}]', '售前 Agent', 'null');

-- ----------------------------
-- Table structure for orders
-- ----------------------------
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `order_no` varchar(50) NOT NULL COMMENT '订单号',
  `total_amount` decimal(10,2) NOT NULL COMMENT '订单总金额',
  `status` varchar(30) DEFAULT 'pending_payment' COMMENT '状态: pending_payment/paid/shipped/delivered/completed/cancelled',
  `shipping_address` text COMMENT '收货地址',
  `payment_method` varchar(30) DEFAULT NULL COMMENT '支付方式',
  `paid_at` timestamp NULL DEFAULT NULL COMMENT '支付时间',
  `shipped_at` timestamp NULL DEFAULT NULL COMMENT '发货时间',
  `delivered_at` timestamp NULL DEFAULT NULL COMMENT '送达时间',
  `completed_at` timestamp NULL DEFAULT NULL COMMENT '完成时间',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_order_no` (`order_no`),
  KEY `idx_status` (`status`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- ----------------------------
-- Records of orders
-- ----------------------------
INSERT INTO `orders` VALUES ('1', '15', 'ORD20261023350805', '37481.17', 'shipped', '上海市浦东新区陆家嘴环路1000号', 'unionpay', '2026-10-04 02:06:07', null, null, null, '2026-10-03 19:06:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('2', '10', 'ORD20261023573899', '354.68', 'delivered', '深圳市南山区科技园南区', 'wechat', '2026-10-18 14:49:07', null, null, null, '2026-10-16 19:49:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('3', '7', 'ORD20261023533348', '29039.01', 'cancelled', '深圳市南山区科技园南区', null, null, null, null, null, '2026-10-15 01:44:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('4', '16', 'ORD20261023476709', '421.16', 'shipped', '重庆市渝中区解放碑民生路235号', 'wechat', '2026-10-07 18:10:07', null, null, null, '2026-10-07 09:10:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('5', '25', 'ORD20261023486646', '664.29', 'delivered', '西安市雁塔区小寨东路126号', 'unionpay', '2026-10-01 19:44:07', null, null, null, '2026-09-29 23:44:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('6', '5', 'ORD20261023171929', '6988.62', 'completed', '深圳市南山区科技园南区', 'alipay', '2026-09-30 05:23:07', null, null, null, '2026-09-29 16:23:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('7', '24', 'ORD20261023260132', '122.52', 'cancelled', '南京市鼓楼区中山路321号', null, null, null, null, null, '2026-10-20 03:12:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('8', '16', 'ORD20261023842750', '29751.42', 'shipped', '北京市朝阳区建国路100号', 'unionpay', '2026-09-30 14:48:07', null, null, null, '2026-09-28 23:48:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('9', '17', 'ORD20261023172522', '6863.10', 'cancelled', '武汉市洪山区珞喻路1037号', null, null, null, null, null, '2026-10-20 22:11:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('10', '16', 'ORD20261023492466', '15774.40', 'shipped', '重庆市渝中区解放碑民生路235号', 'wechat', '2026-10-13 11:19:07', null, null, null, '2026-10-12 13:19:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('11', '12', 'ORD20261023129235', '1491.64', 'completed', '武汉市洪山区珞喻路1037号', 'alipay', '2026-09-24 09:27:07', null, null, null, '2026-09-23 09:27:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('12', '28', 'ORD20261023445594', '417.44', 'delivered', '成都市武侯区天府大道北段1700号', 'alipay', '2026-10-20 16:36:07', null, null, null, '2026-10-19 19:36:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('13', '2', 'ORD20261023694973', '2151.63', 'delivered', '南京市鼓楼区中山路321号', 'alipay', '2026-09-29 14:48:07', null, null, null, '2026-09-28 12:48:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('14', '7', 'ORD20261023239413', '8106.60', 'completed', '重庆市渝中区解放碑民生路235号', 'wechat', '2026-09-24 19:04:07', null, null, null, '2026-09-22 21:04:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('15', '7', 'ORD20261023365334', '1898.29', 'delivered', '西安市雁塔区小寨东路126号', 'wechat', '2026-09-26 15:04:07', null, null, null, '2026-09-25 06:04:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('16', '14', 'ORD20261023303523', '19831.64', 'delivered', '重庆市渝中区解放碑民生路235号', 'alipay', '2026-10-14 10:32:07', null, null, null, '2026-10-12 13:32:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('17', '20', 'ORD20261023612884', '7147.03', 'shipped', '上海市浦东新区陆家嘴环路1000号', 'wechat', '2026-10-11 20:45:07', null, null, null, '2026-10-11 01:45:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('18', '3', 'ORD20261023345668', '1145.42', 'pending_payment', '深圳市南山区科技园南区', null, null, null, null, null, '2026-09-22 23:51:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('19', '29', 'ORD20261023122760', '31102.35', 'shipped', '南京市鼓楼区中山路321号', 'wechat', '2026-10-02 12:56:07', null, null, null, '2026-10-01 19:56:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('20', '26', 'ORD20261023286128', '77.45', 'delivered', '北京市朝阳区建国路100号', 'credit_card', '2026-10-14 05:53:07', null, null, null, '2026-10-12 09:53:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('21', '12', 'ORD20261023782814', '3269.01', 'cancelled', '杭州市西湖区文三路478号', null, null, null, null, null, '2026-10-20 20:18:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('22', '20', 'ORD20261023902772', '247.17', 'shipped', '北京市朝阳区建国路100号', 'alipay', '2026-10-02 20:57:07', null, null, null, '2026-10-01 05:57:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('23', '16', 'ORD20261023257973', '48924.05', 'shipped', '广州市天河区天河路385号', 'credit_card', '2026-10-17 02:52:07', null, null, null, '2026-10-15 10:52:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('24', '18', 'ORD20261023764274', '2606.76', 'shipped', '北京市朝阳区建国路100号', 'wechat', '2026-10-15 14:19:07', null, null, null, '2026-10-14 18:19:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('25', '2', 'ORD20261023106903', '10343.65', 'completed', '重庆市渝中区解放碑民生路235号', 'alipay', '2026-09-26 22:20:07', null, null, null, '2026-09-26 10:20:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('26', '15', 'ORD20261023920047', '748.04', 'shipped', '杭州市西湖区文三路478号', 'wechat', '2026-10-06 05:04:07', null, null, null, '2026-10-06 00:04:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('27', '24', 'ORD20261023691407', '1513.67', 'shipped', '上海市浦东新区陆家嘴环路1000号', 'alipay', '2026-09-24 15:47:07', null, null, null, '2026-09-23 20:47:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('28', '16', 'ORD20261023499795', '119.30', 'shipped', '深圳市南山区科技园南区', 'alipay', '2026-10-06 10:36:07', null, null, null, '2026-10-05 00:36:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('29', '31', 'ORD20261023292562', '5211.20', 'completed', '深圳市南山区科技园南区', 'unionpay', '2026-10-19 17:36:07', null, null, null, '2026-10-18 10:36:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('30', '29', 'ORD20261023928558', '175.48', 'delivered', '西安市雁塔区小寨东路126号', 'alipay', '2026-10-17 11:34:07', null, null, null, '2026-10-15 22:34:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('31', '27', 'ORD20261023495598', '812.42', 'delivered', '重庆市渝中区解放碑民生路235号', 'alipay', '2026-10-15 23:07:07', null, null, null, '2026-10-15 13:07:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('32', '25', 'ORD20261023373351', '9865.91', 'shipped', '上海市浦东新区陆家嘴环路1000号', 'alipay', '2026-09-30 02:51:07', null, null, null, '2026-09-29 03:51:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('33', '28', 'ORD20261023863220', '3481.82', 'shipped', '南京市鼓楼区中山路321号', 'unionpay', '2026-10-18 05:25:07', null, null, null, '2026-10-16 16:25:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('34', '29', 'ORD20261023844831', '3751.42', 'shipped', '上海市浦东新区陆家嘴环路1000号', 'alipay', '2026-10-20 11:55:07', null, null, null, '2026-10-20 03:55:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('35', '23', 'ORD20261023181334', '554.22', 'completed', '上海市浦东新区陆家嘴环路1000号', 'wechat', '2026-10-13 21:54:07', null, null, null, '2026-10-13 02:54:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('36', '22', 'ORD20261023364917', '810.60', 'shipped', '南京市鼓楼区中山路321号', 'wechat', '2026-10-02 08:20:07', null, null, null, '2026-09-30 17:20:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('37', '6', 'ORD20261023633879', '46658.49', 'completed', '武汉市洪山区珞喻路1037号', 'wechat', '2026-10-12 13:07:07', null, null, null, '2026-10-11 15:07:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('38', '21', 'ORD20261023353668', '50374.80', 'delivered', '重庆市渝中区解放碑民生路235号', 'alipay', '2026-10-06 23:10:07', null, null, null, '2026-10-05 09:10:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('39', '9', 'ORD20261023835566', '2413.57', 'pending_payment', '上海市浦东新区陆家嘴环路1000号', null, null, null, null, null, '2026-09-24 15:17:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('40', '9', 'ORD20261023307405', '17207.11', 'shipped', '武汉市洪山区珞喻路1037号', 'unionpay', '2026-10-10 20:01:07', null, null, null, '2026-10-09 12:01:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('41', '30', 'ORD20261023970175', '10705.57', 'delivered', '北京市朝阳区建国路100号', 'alipay', '2026-10-23 18:17:07', null, null, null, '2026-10-22 09:17:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('42', '13', 'ORD20261023102453', '25502.12', 'completed', '成都市武侯区天府大道北段1700号', 'wechat', '2026-10-03 15:57:07', null, null, null, '2026-10-02 17:57:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('43', '14', 'ORD20261023228050', '6753.06', 'completed', '武汉市洪山区珞喻路1037号', 'wechat', '2026-09-23 10:21:07', null, null, null, '2026-09-23 02:21:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('44', '9', 'ORD20261023811539', '22450.52', 'delivered', '成都市武侯区天府大道北段1700号', 'credit_card', '2026-09-23 02:45:07', null, null, null, '2026-09-22 16:45:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('45', '30', 'ORD20261023802965', '1183.93', 'shipped', '杭州市西湖区文三路478号', 'unionpay', '2026-10-12 21:21:07', null, null, null, '2026-10-11 22:21:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('46', '14', 'ORD20261023191869', '63.63', 'shipped', '深圳市南山区科技园南区', 'alipay', '2026-10-25 08:08:07', null, null, null, '2026-10-23 09:08:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('47', '24', 'ORD20261023737656', '1157.10', 'shipped', '武汉市洪山区珞喻路1037号', 'unionpay', '2026-10-15 01:23:07', null, null, null, '2026-10-14 06:23:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('48', '23', 'ORD20261023307689', '66.53', 'shipped', '西安市雁塔区小寨东路126号', 'credit_card', '2026-10-02 16:39:07', null, null, null, '2026-10-01 00:39:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('49', '27', 'ORD20261023357635', '1593.73', 'shipped', '杭州市西湖区文三路478号', 'unionpay', '2026-10-18 03:11:07', null, null, null, '2026-10-17 04:11:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('50', '19', 'ORD20261023255250', '51810.78', 'shipped', '成都市武侯区天府大道北段1700号', 'alipay', '2026-10-08 06:23:07', null, null, null, '2026-10-07 19:23:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('51', '20', 'ORD20261023922271', '1122.45', 'completed', '成都市武侯区天府大道北段1700号', 'wechat', '2026-10-03 07:53:07', null, null, null, '2026-10-01 07:53:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('52', '27', 'ORD20261023522474', '21994.83', 'shipped', '北京市朝阳区建国路100号', 'unionpay', '2026-09-23 12:22:07', null, null, null, '2026-09-22 19:22:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('53', '19', 'ORD20261023781143', '6551.28', 'completed', '杭州市西湖区文三路478号', 'alipay', '2026-10-09 22:50:07', null, null, null, '2026-10-09 12:50:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('54', '28', 'ORD20261023428735', '2766.83', 'pending_payment', '北京市朝阳区建国路100号', null, null, null, null, null, '2026-09-30 06:37:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('55', '4', 'ORD20261023725877', '1788.90', 'completed', '成都市武侯区天府大道北段1700号', 'alipay', '2026-09-29 11:00:07', null, null, null, '2026-09-27 19:00:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('56', '20', 'ORD20261023604588', '1727.97', 'completed', '重庆市渝中区解放碑民生路235号', 'wechat', '2026-10-18 02:27:07', null, null, null, '2026-10-16 10:27:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('57', '30', 'ORD20261023680313', '815.45', 'shipped', '西安市雁塔区小寨东路126号', 'wechat', '2026-09-29 01:12:07', null, null, null, '2026-09-27 12:12:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('58', '16', 'ORD20261023960598', '698.38', 'completed', '深圳市南山区科技园南区', 'wechat', '2026-10-11 07:57:07', null, null, null, '2026-10-09 14:57:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('59', '5', 'ORD20261023206485', '12289.94', 'delivered', '西安市雁塔区小寨东路126号', 'wechat', '2026-10-08 23:27:07', null, null, null, '2026-10-08 12:27:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('60', '14', 'ORD20261023629215', '53377.04', 'completed', '杭州市西湖区文三路478号', 'wechat', '2026-10-24 04:34:07', null, null, null, '2026-10-22 14:34:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('61', '5', 'ORD20261023764512', '17450.02', 'shipped', '南京市鼓楼区中山路321号', 'alipay', '2026-10-10 09:18:07', null, null, null, '2026-10-09 16:18:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('62', '15', 'ORD20261023713815', '263.82', 'completed', '重庆市渝中区解放碑民生路235号', 'alipay', '2026-09-24 17:52:07', null, null, null, '2026-09-24 06:52:07', '2026-10-23 17:15:11');
INSERT INTO `orders` VALUES ('63', '30', 'ORD20261023576672', '71.73', 'delivered', '北京市朝阳区建国路100号', 'alipay', '2026-10-11 00:00:07', null, null, null, '2026-10-09 08:00:07', '2026-10-23 17:15:11');

-- ----------------------------
-- Table structure for order_items
-- ----------------------------
DROP TABLE IF EXISTS `order_items`;
CREATE TABLE `order_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) NOT NULL COMMENT '订单ID',
  `product_id` int(11) NOT NULL COMMENT '商品ID',
  `product_name` varchar(200) NOT NULL COMMENT '商品名称',
  `price` decimal(10,2) NOT NULL COMMENT '单价',
  `quantity` int(11) NOT NULL COMMENT '数量',
  `subtotal` decimal(10,2) NOT NULL COMMENT '小计',
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_product_id` (`product_id`),
  CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=121 DEFAULT CHARSET=utf8mb4 COMMENT='订单项表';

-- ----------------------------
-- Records of order_items
-- ----------------------------
INSERT INTO `order_items` VALUES ('1', '1', '26', 'Dell XPS 15', '17828.24', '2', '35656.48');
INSERT INTO `order_items` VALUES ('2', '1', '16', '跑步鞋', '608.23', '3', '1824.69');
INSERT INTO `order_items` VALUES ('3', '2', '50', '防晒霜', '177.34', '2', '354.68');
INSERT INTO `order_items` VALUES ('4', '3', '22', 'Samsung Galaxy S24 Ultra', '9582.77', '3', '28748.31');
INSERT INTO `order_items` VALUES ('5', '3', '39', 'Nut Gift Box', '145.35', '2', '290.70');
INSERT INTO `order_items` VALUES ('6', '4', '45', '进口巧克力', '223.67', '1', '223.67');
INSERT INTO `order_items` VALUES ('7', '4', '42', '坚果礼盒', '197.49', '1', '197.49');
INSERT INTO `order_items` VALUES ('9', '5', '19', '智能手环', '221.43', '3', '664.29');
INSERT INTO `order_items` VALUES ('10', '6', '10', '咖啡机', '3494.31', '2', '6988.62');
INSERT INTO `order_items` VALUES ('11', '7', '17', '瑜伽垫', '122.52', '1', '122.52');
INSERT INTO `order_items` VALUES ('12', '8', '10', '咖啡机', '3516.16', '1', '3516.16');
INSERT INTO `order_items` VALUES ('13', '8', '25', 'MacBook Pro 16', '26235.26', '1', '26235.26');
INSERT INTO `order_items` VALUES ('14', '9', '29', 'Men T-Shirt', '81.44', '1', '81.44');
INSERT INTO `order_items` VALUES ('15', '9', '7', '智能扫地机器人', '3390.83', '2', '6781.66');
INSERT INTO `order_items` VALUES ('16', '10', '9', '电动牙刷', '404.02', '3', '1212.06');
INSERT INTO `order_items` VALUES ('17', '10', '23', 'Huawei Mate 60 Pro', '7281.17', '2', '14562.34');
INSERT INTO `order_items` VALUES ('18', '11', '35', '女士连衣裙', '470.07', '2', '940.14');
INSERT INTO `order_items` VALUES ('19', '11', '43', '进口牛排', '275.75', '2', '551.50');
INSERT INTO `order_items` VALUES ('20', '12', '17', '瑜伽垫', '153.75', '2', '307.50');
INSERT INTO `order_items` VALUES ('21', '12', '40', '进口蓝莓', '54.97', '2', '109.94');
INSERT INTO `order_items` VALUES ('22', '13', '48', '精华液', '276.42', '3', '829.26');
INSERT INTO `order_items` VALUES ('23', '13', '38', '真丝衬衫', '440.79', '3', '1322.37');
INSERT INTO `order_items` VALUES ('24', '14', '20', 'iPhone 15 Pro', '8106.60', '1', '8106.60');
INSERT INTO `order_items` VALUES ('25', '15', '31', '男士休闲夹克', '614.25', '3', '1842.75');
INSERT INTO `order_items` VALUES ('26', '15', '44', '有机鸡蛋', '55.54', '1', '55.54');
INSERT INTO `order_items` VALUES ('27', '16', '28', 'iPad Pro 12.9', '9915.82', '2', '19831.64');
INSERT INTO `order_items` VALUES ('28', '17', '3', 'Sony WH-1000XM5', '2062.00', '1', '2062.00');
INSERT INTO `order_items` VALUES ('29', '17', '46', '新鲜三文鱼', '128.71', '1', '128.71');
INSERT INTO `order_items` VALUES ('30', '17', '6', 'Nintendo Switch OLED', '2478.16', '2', '4956.32');
INSERT INTO `order_items` VALUES ('31', '18', '11', '无叶风扇', '846.08', '1', '846.08');
INSERT INTO `order_items` VALUES ('33', '18', '12', '《深度学习》', '149.67', '2', '299.34');
INSERT INTO `order_items` VALUES ('34', '19', '14', '《Python数据科学》', '89.15', '3', '267.45');
INSERT INTO `order_items` VALUES ('35', '19', '28', 'iPad Pro 12.9', '10278.30', '3', '30834.90');
INSERT INTO `order_items` VALUES ('36', '20', '15', '《系统设计面试》', '77.45', '1', '77.45');
INSERT INTO `order_items` VALUES ('37', '21', '16', '跑步鞋', '651.06', '1', '651.06');
INSERT INTO `order_items` VALUES ('38', '21', '37', '羽绒服', '872.65', '3', '2617.95');
INSERT INTO `order_items` VALUES ('39', '22', '14', '《Python数据科学》', '82.39', '3', '247.17');
INSERT INTO `order_items` VALUES ('40', '23', '5', 'Apple Watch Ultra 2', '7227.35', '1', '7227.35');
INSERT INTO `order_items` VALUES ('41', '23', '26', 'Dell XPS 15', '13898.90', '3', '41696.70');
INSERT INTO `order_items` VALUES ('42', '24', '37', '羽绒服', '868.92', '3', '2606.76');
INSERT INTO `order_items` VALUES ('43', '25', '5', 'Apple Watch Ultra 2', '6078.89', '1', '6078.89');
INSERT INTO `order_items` VALUES ('44', '25', '6', 'Nintendo Switch OLED', '2006.47', '2', '4012.94');
INSERT INTO `order_items` VALUES ('45', '25', '32', '运动T恤', '125.91', '2', '251.82');
INSERT INTO `order_items` VALUES ('46', '26', '11', '无叶风扇', '748.04', '1', '748.04');
INSERT INTO `order_items` VALUES ('47', '27', '8', '空气净化器', '1513.67', '1', '1513.67');
INSERT INTO `order_items` VALUES ('48', '28', '12', '《深度学习》', '119.30', '1', '119.30');
INSERT INTO `order_items` VALUES ('49', '29', '33', '运动短裤', '90.41', '2', '180.82');
INSERT INTO `order_items` VALUES ('50', '29', '6', 'Nintendo Switch OLED', '2515.19', '2', '5030.38');
INSERT INTO `order_items` VALUES ('51', '30', '41', '有机牛奶', '87.74', '2', '175.48');
INSERT INTO `order_items` VALUES ('52', '31', '42', '坚果礼盒', '145.07', '1', '145.07');
INSERT INTO `order_items` VALUES ('53', '31', '49', '面膜套装', '175.84', '3', '527.52');
INSERT INTO `order_items` VALUES ('54', '31', '44', '有机鸡蛋', '46.61', '3', '139.83');
INSERT INTO `order_items` VALUES ('55', '32', '21', 'iPhone 15 Pro Max', '9865.91', '1', '9865.91');
INSERT INTO `order_items` VALUES ('56', '33', '44', '有机鸡蛋', '43.53', '1', '43.53');
INSERT INTO `order_items` VALUES ('57', '33', '10', '咖啡机', '3438.29', '1', '3438.29');
INSERT INTO `order_items` VALUES ('58', '34', '8', '空气净化器', '1737.26', '2', '3474.52');
INSERT INTO `order_items` VALUES ('59', '34', '29', 'Men T-Shirt', '92.30', '3', '276.90');
INSERT INTO `order_items` VALUES ('60', '35', '17', '瑜伽垫', '131.96', '3', '395.88');
INSERT INTO `order_items` VALUES ('61', '35', '15', '《系统设计面试》', '79.17', '2', '158.34');
INSERT INTO `order_items` VALUES ('62', '36', '42', '坚果礼盒', '156.21', '2', '312.42');
INSERT INTO `order_items` VALUES ('63', '36', '19', '智能手环', '249.09', '2', '498.18');
INSERT INTO `order_items` VALUES ('64', '37', '6', 'Nintendo Switch OLED', '2176.02', '3', '6528.06');
INSERT INTO `order_items` VALUES ('65', '37', '30', '男士商务西装', '1167.18', '1', '1167.18');
INSERT INTO `order_items` VALUES ('66', '37', '24', 'MacBook Pro 14', '12987.75', '3', '38963.25');
INSERT INTO `order_items` VALUES ('67', '38', '30', '男士商务西装', '1078.91', '1', '1078.91');
INSERT INTO `order_items` VALUES ('68', '38', '24', 'MacBook Pro 14', '12908.25', '3', '38724.75');
INSERT INTO `order_items` VALUES ('69', '38', '22', 'Samsung Galaxy S24 Ultra', '10571.14', '1', '10571.14');
INSERT INTO `order_items` VALUES ('70', '39', '31', '男士休闲夹克', '702.23', '1', '702.23');
INSERT INTO `order_items` VALUES ('72', '39', '11', '无叶风扇', '855.67', '2', '1711.34');
INSERT INTO `order_items` VALUES ('73', '40', '26', 'Dell XPS 15', '16897.57', '1', '16897.57');
INSERT INTO `order_items` VALUES ('74', '40', '17', '瑜伽垫', '154.77', '2', '309.54');
INSERT INTO `order_items` VALUES ('75', '41', '34', 'Women Dress', '320.37', '2', '640.74');
INSERT INTO `order_items` VALUES ('76', '41', '22', 'Samsung Galaxy S24 Ultra', '10064.83', '1', '10064.83');
INSERT INTO `order_items` VALUES ('77', '42', '28', 'iPad Pro 12.9', '8991.58', '2', '17983.16');
INSERT INTO `order_items` VALUES ('78', '42', '23', 'Huawei Mate 60 Pro', '7518.96', '1', '7518.96');
INSERT INTO `order_items` VALUES ('79', '43', '4', 'AirPods Pro 2', '2251.02', '3', '6753.06');
INSERT INTO `order_items` VALUES ('80', '44', '27', 'iPad Air', '5084.85', '2', '10169.70');
INSERT INTO `order_items` VALUES ('81', '44', '12', '《深度学习》', '135.12', '2', '270.24');
INSERT INTO `order_items` VALUES ('82', '44', '24', 'MacBook Pro 14', '12010.58', '1', '12010.58');
INSERT INTO `order_items` VALUES ('83', '45', '29', 'Men T-Shirt', '107.32', '2', '214.64');
INSERT INTO `order_items` VALUES ('84', '45', '42', '坚果礼盒', '145.04', '3', '435.12');
INSERT INTO `order_items` VALUES ('85', '45', '16', '跑步鞋', '534.17', '1', '534.17');
INSERT INTO `order_items` VALUES ('86', '46', '40', '进口蓝莓', '63.63', '1', '63.63');
INSERT INTO `order_items` VALUES ('87', '47', '41', '有机牛奶', '106.02', '2', '212.04');
INSERT INTO `order_items` VALUES ('88', '47', '43', '进口牛排', '315.02', '3', '945.06');
INSERT INTO `order_items` VALUES ('89', '48', '40', '进口蓝莓', '66.53', '1', '66.53');
INSERT INTO `order_items` VALUES ('90', '49', '9', '电动牙刷', '435.78', '3', '1307.34');
INSERT INTO `order_items` VALUES ('91', '49', '49', '面膜套装', '129.40', '1', '129.40');
INSERT INTO `order_items` VALUES ('92', '49', '40', '进口蓝莓', '52.33', '3', '156.99');
INSERT INTO `order_items` VALUES ('93', '50', '51', '口红套装', '456.79', '3', '1370.37');
INSERT INTO `order_items` VALUES ('94', '50', '21', 'iPhone 15 Pro Max', '9345.66', '3', '28036.98');
INSERT INTO `order_items` VALUES ('95', '50', '28', 'iPad Pro 12.9', '7467.81', '3', '22403.43');
INSERT INTO `order_items` VALUES ('96', '51', '9', '电动牙刷', '324.17', '3', '972.51');
INSERT INTO `order_items` VALUES ('98', '51', '14', '《Python数据科学》', '74.97', '2', '149.94');
INSERT INTO `order_items` VALUES ('99', '52', '20', 'iPhone 15 Pro', '7331.61', '3', '21994.83');
INSERT INTO `order_items` VALUES ('100', '53', '31', '男士休闲夹克', '696.44', '2', '1392.88');
INSERT INTO `order_items` VALUES ('101', '53', '3', 'Sony WH-1000XM5', '2579.20', '2', '5158.40');
INSERT INTO `order_items` VALUES ('102', '54', '7', '智能扫地机器人', '2766.83', '1', '2766.83');
INSERT INTO `order_items` VALUES ('103', '55', '51', '口红套装', '453.64', '3', '1360.92');
INSERT INTO `order_items` VALUES ('104', '55', '12', '《深度学习》', '142.66', '3', '427.98');
INSERT INTO `order_items` VALUES ('105', '56', '14', '《Python数据科学》', '81.99', '1', '81.99');
INSERT INTO `order_items` VALUES ('106', '56', '38', '真丝衬衫', '548.66', '3', '1645.98');
INSERT INTO `order_items` VALUES ('108', '57', '35', '女士连衣裙', '411.41', '1', '411.41');
INSERT INTO `order_items` VALUES ('109', '57', '32', '运动T恤', '134.68', '3', '404.04');
INSERT INTO `order_items` VALUES ('110', '58', '51', '口红套装', '335.00', '1', '335.00');
INSERT INTO `order_items` VALUES ('111', '58', '42', '坚果礼盒', '181.69', '2', '363.38');
INSERT INTO `order_items` VALUES ('112', '59', '21', 'iPhone 15 Pro Max', '11907.32', '1', '11907.32');
INSERT INTO `order_items` VALUES ('113', '59', '51', '口红套装', '327.28', '1', '327.28');
INSERT INTO `order_items` VALUES ('114', '59', '44', '有机鸡蛋', '55.34', '1', '55.34');
INSERT INTO `order_items` VALUES ('115', '60', '40', '进口蓝莓', '71.35', '2', '142.70');
INSERT INTO `order_items` VALUES ('116', '60', '30', '男士商务西装', '1535.90', '3', '4607.70');
INSERT INTO `order_items` VALUES ('117', '60', '26', 'Dell XPS 15', '16208.88', '3', '48626.64');
INSERT INTO `order_items` VALUES ('118', '61', '28', 'iPad Pro 12.9', '8725.01', '2', '17450.02');
INSERT INTO `order_items` VALUES ('119', '62', '12', '《深度学习》', '131.91', '2', '263.82');
INSERT INTO `order_items` VALUES ('120', '63', '14', '《Python数据科学》', '71.73', '1', '71.73');

-- ----------------------------
-- Table structure for payments
-- ----------------------------
DROP TABLE IF EXISTS `payments`;
CREATE TABLE `payments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `payment_no` varchar(64) NOT NULL COMMENT '支付流水号',
  `order_id` int(11) NOT NULL COMMENT '关联订单ID',
  `user_id` int(11) NOT NULL COMMENT '支付用户ID',
  `amount` decimal(10,2) NOT NULL COMMENT '支付金额',
  `payment_method` varchar(30) NOT NULL COMMENT '支付方式: wechat/alipay/bank_card',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '支付状态: pending/success/failed/refunded',
  `transaction_id` varchar(128) DEFAULT NULL COMMENT '模拟第三方交易号',
  `paid_at` timestamp NULL DEFAULT NULL COMMENT '支付成功时间',
  `refund_amount` decimal(10,2) DEFAULT '0.00' COMMENT '已退款金额',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `payment_no` (`payment_no`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COMMENT='支付记录表';

-- ----------------------------
-- Records of payments
-- ----------------------------
INSERT INTO `payments` VALUES ('1', 'PAY20261023125817', '47', '24', '2490.05', 'wechat', 'success', 'JQ1ST6VMSWOYNLKW1XBL', '2026-10-02 11:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('2', 'PAY20261023359448', '43', '14', '4977.09', 'alipay', 'success', 'WALYWTN32M4Z8U2YAZRZ', '2026-09-27 23:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('3', 'PAY20261023853859', '63', '30', '4390.66', 'alipay', 'success', 'N6W6S50GDBWUN4OR75M5', '2026-10-14 16:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('4', 'PAY20261023206931', '15', '7', '2565.95', 'alipay', 'success', 'Z37GRLHKLBJKEDNA28PQ', '2026-10-11 16:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('5', 'PAY20261023541207', '36', '22', '108.54', 'alipay', 'success', 'QZQ8V5GY90LLI040P25V', '2026-10-07 22:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('6', 'PAY20261023948716', '35', '23', '1222.06', 'wechat', 'success', 'HF23XPAP764AI5SGMXVJ', '2026-10-13 11:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('7', 'PAY20261023394571', '25', '2', '2933.67', 'alipay', 'success', 'XAD8TAM8NBH70W2HTK3H', '2026-10-08 08:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('8', 'PAY20261023209535', '5', '25', '1612.40', 'wechat', 'success', 'TMM4CEMSTDCRZ63JCDV8', '2026-09-29 05:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('9', 'PAY20261023269986', '53', '19', '325.52', 'unionpay', 'success', '44BV0XRU688S3IPUKXXA', '2026-09-24 16:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('10', 'PAY20261023643093', '41', '30', '635.59', 'wechat', 'success', 'UUHCCW4VFZ0NZG9C5UKF', '2026-09-25 00:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('11', 'PAY20261023980617', '3', '7', '1493.27', 'wechat', 'failed', 'F1REB9FIG2T0KQKK2MW8', null, '0.00', null, '2026-10-23 15:54:06', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('12', 'PAY20261023613205', '13', '2', '4728.06', 'unionpay', 'success', 'YBHJ8Y8QVVDB4SFYW4RU', null, '0.00', null, '2026-10-23 15:54:06', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('13', 'PAY20261023668987', '31', '27', '1325.04', 'wechat', 'success', '9TQKIVR8QIX11KYZFAG3', '2026-10-16 10:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('14', 'PAY20261023681921', '48', '23', '1389.46', 'alipay', 'success', '76JJ82TB2U0OQF8OS3X0', '2026-09-23 05:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('15', 'PAY20261023944613', '32', '25', '1510.40', 'unionpay', 'refunded', '3KF36NFXZG27ZOB7SCJ8', '2026-10-12 10:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('16', 'PAY20261023386668', '49', '27', '2164.13', 'wechat', 'success', 'DHZIOGZT8S2JWEFQMY3E', '2026-10-19 13:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('17', 'PAY20261023157620', '34', '29', '2165.68', 'unionpay', 'success', 'UG85WIIY281PE0X9GPGS', '2026-10-13 15:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('18', 'PAY20261023596839', '6', '5', '2677.99', 'alipay', 'success', 'K9ASTSN4PY9HT6DKOESV', '2026-09-30 07:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('19', 'PAY20261023932206', '28', '16', '4932.91', 'wechat', 'success', '7ELWUJUUROOI3Z0PHP3O', '2026-10-04 23:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('20', 'PAY20261023178830', '61', '5', '3645.65', 'alipay', 'success', 'UI8DEH75RNYX5RND1JYH', '2026-10-08 13:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('21', 'PAY20261023166088', '40', '9', '4173.49', 'alipay', 'success', 'TA2TD9K6H2855PTMCS4X', '2026-10-11 17:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('22', 'PAY20261023568309', '55', '4', '312.01', 'alipay', 'success', 'VV49N3SZWJ7NVQQNYW9P', '2026-10-03 07:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 17:09:44');
INSERT INTO `payments` VALUES ('23', 'PAY20261023211445', '12', '28', '556.10', 'credit_card', 'success', 'JAHMCIN3RTK9ZLLHOGNH', '2026-10-08 22:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('24', 'PAY20261023755115', '33', '28', '2411.67', 'alipay', 'success', 'REA2WQT5YE993P1QV67O', '2026-10-01 10:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('25', 'PAY20261023857787', '24', '18', '1062.79', 'alipay', 'success', '9ZTX6Y75Q1YZOKZJ1FNM', '2026-10-08 06:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('26', 'PAY20261023534717', '46', '14', '4439.37', 'unionpay', 'success', 'VLJYWAC2PSO4YAZVRCWF', '2026-10-11 19:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('27', 'PAY20261023966624', '26', '15', '2354.20', 'credit_card', 'success', '2IBOXIZG67PRMWE9XZ9Z', '2026-10-06 00:54:07', '0.00', null, '2026-10-23 15:54:06', '2026-10-23 15:54:06');
INSERT INTO `payments` VALUES ('28', 'PAY20261023532064', '39', '9', '4655.60', 'wechat', 'pending', 'VQ310ERVK8Q7RKN0IVE1', null, '0.00', null, '2026-10-23 15:54:06', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('29', 'PAY20261023508857', '50', '19', '3632.09', 'alipay', 'success', '43QACKSMQ5EAYXCPJWTM', '2026-10-23 09:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('30', 'PAY20261023941695', '54', '28', '188.19', 'alipay', 'pending', 'ILGFBW55JDVLRVD2PHP3', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('31', 'PAY20261023234677', '18', '3', '3241.04', 'unionpay', 'pending', 'METT12CV8YXJZ1532T1E', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('32', 'PAY20261023426764', '10', '16', '802.93', 'alipay', 'success', 'TYN31Z1WPSA06L7S8EYH', '2026-10-09 19:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('33', 'PAY20261023513035', '29', '31', '4941.19', 'wechat', 'success', 'OQRSHCFJTCIJQSHUVFK2', '2026-09-24 13:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('34', 'PAY20261023616085', '51', '20', '1661.07', 'alipay', 'success', 'YAZSSA9R8NJFLCIMHWDQ', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('35', 'PAY20261023233327', '20', '26', '1169.91', 'unionpay', 'success', '7LL5GNDZOO6I8L1IMI79', '2026-10-02 23:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('36', 'PAY20261023145709', '4', '16', '1240.87', 'credit_card', 'success', '3M21JJ7OYH2D1D7JN822', '2026-10-21 07:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:09:44');
INSERT INTO `payments` VALUES ('37', 'PAY20261023979921', '1', '15', '1534.25', 'wechat', 'success', 'K0GP46ZDZSYVZH9PLUGE', '2026-09-25 08:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('38', 'PAY20261023909449', '19', '29', '1216.02', 'alipay', 'success', '3PZPOYC2UO53QRVTNQO6', '2026-10-13 09:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('39', 'PAY20261023706055', '2', '10', '4840.45', 'wechat', 'success', 'PJWC6VW9ONQ73TBKX5LB', '2026-09-28 15:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('40', 'PAY20261023592070', '16', '14', '4072.00', 'credit_card', 'success', 'JP3DTK68GWPUJ7Y8XMLA', '2026-10-07 21:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('41', 'PAY20261023290836', '17', '20', '4281.93', 'credit_card', 'refunded', 'WCVP8X0R71LLY0FRVZ01', '2026-10-08 19:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('42', 'PAY20261023190522', '7', '24', '266.27', 'unionpay', 'pending', 'RJU6OG6UNTBY1KNI2EUU', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('43', 'PAY20261023929660', '21', '12', '1965.99', 'alipay', 'pending', 'RSE4KX5290X3OEDDCWM1', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('44', 'PAY20261023839272', '23', '16', '3497.61', 'credit_card', 'refunded', 'U2HLU9UR87CG98PN2DL7', '2026-10-07 20:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('45', 'PAY20261023498540', '14', '7', '3907.50', 'alipay', 'success', 'UCCROGEM6R413Z8Y98HL', '2026-10-09 13:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('46', 'PAY20261023323339', '30', '29', '4485.98', 'alipay', 'success', 'LXYSSMJFCL4EM6M82BBI', '2026-10-01 03:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('47', 'PAY20261023598695', '42', '13', '3102.80', 'alipay', 'success', 'HS5VU6DNU6R4L6KPOLE4', '2026-10-07 23:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('48', 'PAY20261023261409', '56', '20', '3508.78', 'wechat', 'success', 'LPL8NLNU25QV0UZRJXH0', '2026-10-18 14:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:09:44');
INSERT INTO `payments` VALUES ('49', 'PAY20261023636942', '58', '16', '675.68', 'alipay', 'success', 'VOFZDL8FRZW4A7YCIBBI', '2026-10-11 20:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:09:44');
INSERT INTO `payments` VALUES ('50', 'PAY20261023908603', '22', '20', '3594.18', 'alipay', 'success', 'JF63ESZMTALPC7YAZ6DN', '2026-09-27 12:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('51', 'PAY20261023325338', '57', '30', '1442.48', 'alipay', 'success', 'GIKINM9A16TLQL2C4AZ9', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('52', 'PAY20261023234978', '45', '30', '3145.06', 'alipay', 'success', 'DXB0IX4Q633MACY7ZMR0', '2026-10-02 11:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('53', 'PAY20261023431072', '38', '21', '3190.06', 'wechat', 'success', '01E9A0B24HL4F9VXBNE9', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('54', 'PAY20261023678016', '11', '12', '4159.64', 'alipay', 'success', 'IQIQVLBGEKDZ16RMETVV', '2026-10-11 05:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('55', 'PAY20261023997857', '52', '27', '2549.24', 'alipay', 'success', 'W7MML1O292G0KBNM8QT9', '2026-10-19 16:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('56', 'PAY20261023817877', '27', '24', '2762.86', 'alipay', 'refunded', '84JK3QT0LUW7GHQ1JFVY', '2026-10-09 21:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('57', 'PAY20261023950587', '9', '17', '2397.06', 'wechat', 'pending', 'J6EIQSC0FTHBT74FSYB0', null, '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:15:11');
INSERT INTO `payments` VALUES ('58', 'PAY20261023564134', '37', '6', '1454.55', 'alipay', 'success', 'YP9P6S400HG66K5Y6F5S', '2026-10-18 01:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('59', 'PAY20261023918359', '44', '9', '3718.96', 'unionpay', 'success', 'RW4N5BMSQ94GN41ZIE73', '2026-10-21 01:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('60', 'PAY20261023632728', '59', '5', '3361.41', 'alipay', 'success', 'DDPXA7E13JOHM5FFW04Y', '2026-10-17 13:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('61', 'PAY20261023126231', '8', '16', '2409.93', 'alipay', 'success', 'YRZN0YCLF417RJ8TDGN3', '2026-09-24 07:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('62', 'PAY20261023120818', '60', '14', '4043.29', 'wechat', 'success', 'ILCUNE2SQXJ4ACSU98XW', '2026-10-21 23:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 15:54:07');
INSERT INTO `payments` VALUES ('63', 'PAY20261023617314', '62', '15', '2912.59', 'alipay', 'success', 'WHGJFO7HNN1PT5NGU5U9', '2026-10-07 05:54:07', '0.00', null, '2026-10-23 15:54:07', '2026-10-23 17:09:44');

-- ----------------------------
-- Table structure for products
-- ----------------------------
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL COMMENT '商品名称',
  `description` text COMMENT '商品描述',
  `price` decimal(10,2) NOT NULL COMMENT '价格',
  `stock` int(11) DEFAULT '0' COMMENT '库存',
  `category_id` int(11) DEFAULT NULL COMMENT '分类ID',
  `main_image` varchar(500) DEFAULT NULL COMMENT '主图URL',
  `images` json DEFAULT NULL COMMENT '商品图片列表',
  `specifications` json DEFAULT NULL COMMENT '商品规格',
  `status` varchar(20) DEFAULT 'active' COMMENT '状态: active/inactive',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_status` (`status`),
  KEY `idx_price` (`price`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COMMENT='商品表';

-- ----------------------------
-- Records of products
-- ----------------------------
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('3', 'Sony WH-1000XM5', '顶级降噪耳机，30小时续航', '2499.00', '100', '4', 'https://picsum.photos/400/400?random=88', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('4', 'AirPods Pro 2', '主动降噪，空间音频，MagSafe充电', '1899.00', '150', '4', 'https://picsum.photos/400/400?random=194', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('5', 'Apple Watch Ultra 2', '钛金属表壳，精准双频GPS，100米防水', '6499.00', '35', '4', 'https://picsum.photos/400/400?random=82', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('6', 'Nintendo Switch OLED', '7英寸OLED屏幕，增强型音频', '2499.00', '80', '4', 'https://picsum.photos/400/400?random=9', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('7', '智能扫地机器人', '激光导航，自动集尘，智能规划', '2999.00', '40', '4', 'https://picsum.photos/400/400?random=5', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('8', '空气净化器', 'HEPA滤网，去除99.97%颗粒物，静音模式', '1599.00', '55', '4', 'https://picsum.photos/400/400?random=80', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('9', '电动牙刷', '声波震动，5种模式，IPX7防水', '399.00', '120', '4', 'https://picsum.photos/400/400?random=187', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('10', '咖啡机', '全自动意式，一键拿铁，19bar压力', '3499.00', '30', '12', 'https://picsum.photos/400/400?random=166', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('11', '无叶风扇', '塔式设计，10档风速，.remote控制', '899.00', '65', '4', 'https://picsum.photos/400/400?random=188', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('12', '《深度学习》', 'Ian Goodfellow著，AI领域经典教材', '128.00', '80', '11', 'https://picsum.photos/400/400?random=185', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('13', '《JavaScript高级编程》', '前端开发圣经，第4版，全面更新', '99.00', '100', '11', 'https://picsum.photos/400/400?random=188', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('14', '《Python数据科学》', '数据科学入门到实践，含大量案例', '79.00', '120', '11', 'https://picsum.photos/400/400?random=181', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('15', '《系统设计面试》', '深入剖析系统设计，程序员必读', '89.00', '90', '11', 'https://picsum.photos/400/400?random=59', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('16', '跑步鞋', '缓震科技，透气网面，轻量设计', '599.00', '100', '10', 'https://picsum.photos/400/400?random=105', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('17', '瑜伽垫', 'TPE环保材质，6mm加厚，防滑纹理', '129.00', '150', '10', 'https://picsum.photos/400/400?random=73', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('18', '登山背包', '50L大容量，防水面料，人体工学', '399.00', '60', '10', 'https://picsum.photos/400/400?random=116', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('19', '智能手环', '心率监测，睡眠追踪，14天续航', '249.00', '180', '4', 'https://picsum.photos/400/400?random=102', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('20', 'iPhone 15 Pro', 'Apple flagship phone with A17 Pro chip', '7999.00', '100', '1', 'https://picsum.photos/400/400?random=162', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('21', 'iPhone 15 Pro Max', 'Apple 最新旗舰手机，A17 Pro 芯片，钛金属设计', '9999.00', '50', '1', 'https://picsum.photos/400/400?random=50', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('22', 'Samsung Galaxy S24 Ultra', '三星旗舰手机，S Pen，2亿像素相机', '8999.00', '60', '1', 'https://picsum.photos/400/400?random=97', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('23', 'Huawei Mate 60 Pro', '华为旗舰手机，麒麟9000S，卫星通信', '7999.00', '40', '1', 'https://picsum.photos/400/400?random=129', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('24', 'MacBook Pro 14', 'M3 Pro chip professional laptop', '14999.00', '50', '2', 'https://picsum.photos/400/400?random=90', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('25', 'MacBook Pro 16', 'M3 Max 芯片，专业级笔记本电脑', '24999.00', '30', '2', 'https://picsum.photos/400/400?random=194', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('26', 'Dell XPS 15', '英特尔 i9，32GB RAM，OLED 屏幕', '15999.00', '25', '2', 'https://picsum.photos/400/400?random=56', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('27', 'iPad Air', 'Lightweight and portable tablet', '4799.00', '80', '3', 'https://picsum.photos/400/400?random=110', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('28', 'iPad Pro 12.9', 'M2 芯片，Liquid Retina XDR 显示屏', '8999.00', '45', '3', 'https://picsum.photos/400/400?random=120', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('29', 'Men T-Shirt', 'Pure cotton comfortable t-shirt', '99.00', '500', '5', 'https://picsum.photos/400/400?random=86', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('30', '男士商务西装', '意大利进口面料，修身剪裁，商务必备', '1299.00', '60', '5', 'https://picsum.photos/400/400?random=93', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('31', '男士休闲夹克', '春秋款，防风面料，多口袋设计', '599.00', '80', '5', 'https://picsum.photos/400/400?random=38', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('32', '运动T恤', '速干面料，透气排汗，多色可选', '129.00', '200', '5', 'https://picsum.photos/400/400?random=156', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('33', '运动短裤', '速干透气，弹性腰头，多口袋', '99.00', '180', '5', 'https://picsum.photos/400/400?random=13', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('34', 'Women Dress', 'Summer new dress', '298.00', '300', '6', 'https://picsum.photos/400/400?random=158', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('35', '女士连衣裙', '夏季新款，碎花图案，A字裙摆', '399.00', '120', '6', 'https://picsum.photos/400/400?random=171', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('36', '女士牛仔裤', '高腰修身，弹力面料，经典蓝色', '299.00', '150', '6', 'https://picsum.photos/400/400?random=181', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('37', '羽绒服', '90%白鸭绒，防风保暖，轻便收纳', '899.00', '70', '6', 'https://picsum.photos/400/400?random=96', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('38', '真丝衬衫', '100%桑蚕丝，柔软舒适，商务休闲', '499.00', '50', '6', 'https://picsum.photos/400/400?random=53', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('39', 'Nut Gift Box', 'Selected nut snack gift pack', '128.00', '200', '7', 'https://picsum.photos/400/400?random=169', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('40', '进口蓝莓', '智利进口，新鲜大果，125g*4盒', '59.90', '200', '7', 'https://picsum.photos/400/400?random=41', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('41', '有机牛奶', '新西兰进口，全脂纯牛奶，1L*6盒', '89.00', '150', '8', 'https://picsum.photos/400/400?random=70', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('42', '坚果礼盒', '精选6种坚果，年货礼盒装，1000g', '168.00', '100', '7', 'https://picsum.photos/400/400?random=157', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('43', '进口牛排', '澳洲安格斯，原切西冷，200g*4片', '299.00', '80', '7', 'https://picsum.photos/400/400?random=17', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('44', '有机鸡蛋', '散养土鸡蛋，30枚装，营养健康', '49.90', '120', '7', 'https://picsum.photos/400/400?random=174', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('45', '进口巧克力', '比利时手工巧克力，礼盒装，24颗', '199.00', '90', '7', 'https://picsum.photos/400/400?random=193', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('46', '新鲜三文鱼', '挪威进口，冰鲜三文鱼，500g', '158.00', '60', '7', 'https://picsum.photos/400/400?random=67', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('47', '有机蔬菜礼盒', '时令蔬菜，8种新鲜蔬菜，3kg', '79.00', '100', '7', 'https://picsum.photos/400/400?random=170', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('48', '精华液', '玻尿酸精华，深层补水，30ml', '299.00', '90', '9', 'https://picsum.photos/400/400?random=2', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('49', '面膜套装', '补水面膜，20片装，温和配方', '159.00', '120', '9', 'https://picsum.photos/400/400?random=107', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('50', '防晒霜', 'SPF50+ PA++++，清爽不油腻，50ml', '189.00', '100', '9', 'https://picsum.photos/400/400?random=59', null, null, 'active');
INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `category_id`, `main_image`, `images`, `specifications`, `status`) VALUES ('51', '口红套装', '丝绒质地，4色套装，持久显色', '399.00', '70', '9', 'https://picsum.photos/400/400?random=182', null, null, 'active');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL COMMENT '用户名',
  `password_hash` varchar(255) NOT NULL COMMENT '密码哈希',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `nickname` varchar(100) DEFAULT NULL COMMENT '昵称',
  `avatar` varchar(500) DEFAULT NULL COMMENT '头像URL',
  `role` varchar(20) DEFAULT 'user' COMMENT '角色: admin/user',
  `status` varchar(20) DEFAULT 'active' COMMENT '状态: active/inactive',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  KEY `idx_username` (`username`),
  KEY `idx_email` (`email`),
  KEY `idx_phone` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=32 DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES ('1', 'admin', '$2b$12$Glf0bsynwFLzzDlDXFLoNuxLyWsw46vpJcX.xtgnJjWz/bAJjapFq', 'admin@eshop.com', '13800000000', '管理员', null, 'admin', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('2', 'user1', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user1@example.com', '13900000001', '用户一', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('3', 'user2', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user2@example.com', '13900000002', '用户二', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('4', 'user3', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user3@example.com', '13900000003', '用户三', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('5', 'user4', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user4@example.com', '13900000004', '用户四', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('6', 'user5', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user5@example.com', '13900000005', '用户五', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('7', 'user6', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user6@example.com', '13900000006', '用户六', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('8', 'user7', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user7@example.com', '13900000007', '用户七', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('9', 'user8', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user8@example.com', '13900000008', '用户八', null, 'user', 'active', '2026-10-23 14:08:27', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('10', 'user9', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user9@example.com', '13900000009', '小明', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('11', 'user10', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user10@example.com', '13900000010', '小红', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('12', 'user11', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user11@example.com', '13900000011', '小华', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('13', 'user12', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user12@example.com', '13900000012', '小李', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('14', 'user13', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user13@example.com', '13900000013', '小王', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('15', 'user14', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user14@example.com', '13900000014', '小张', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('16', 'user15', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user15@example.com', '13900000015', '小刘', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('17', 'user16', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user16@example.com', '13900000016', '小陈', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('18', 'user17', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user17@example.com', '13900000017', '杨光', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('19', 'user18', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user18@example.com', '13900000018', '黄丽', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('20', 'user19', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user19@example.com', '13900000019', '周强', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('21', 'user20', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user20@example.com', '13900000020', '吴敏', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('22', 'user21', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user21@example.com', '13900000021', '徐静', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('23', 'user22', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user22@example.com', '13900000022', '孙涛', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('24', 'user23', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user23@example.com', '13900000023', '马超', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('25', 'user24', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user24@example.com', '13900000024', '朱婷', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('26', 'user25', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user25@example.com', '13900000025', '胡杰', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('27', 'user26', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user26@example.com', '13900000026', '郭芳', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('28', 'user27', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user27@example.com', '13900000027', '林峰', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('29', 'user28', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user28@example.com', '13900000028', '何雪', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('30', 'user29', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user29@example.com', '13900000029', '高远', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');
INSERT INTO `users` VALUES ('31', 'user30', '$2b$12$lTgJB6rnCa2lAxvB86WEUOcccuiEXtb870K0E.xef8TV8V8d61Nki', 'user30@example.com', '13900000030', '罗敏', null, 'user', 'active', '2026-10-23 15:21:34', '2026-10-23 15:49:44');

-- ----------------------------
-- Table structure for user_browsing_history
-- ----------------------------
DROP TABLE IF EXISTS `user_browsing_history`;
CREATE TABLE `user_browsing_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `product_id` int(11) NOT NULL COMMENT '商品ID',
  `browsing_type` enum('product_detail','category','search_result','recommendation') DEFAULT 'product_detail' COMMENT '浏览类型',
  `source` varchar(100) DEFAULT NULL COMMENT '来源页面',
  `duration_seconds` int(11) DEFAULT '0' COMMENT '浏览时长（秒）',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_browsing_type` (`browsing_type`),
  CONSTRAINT `user_browsing_history_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_browsing_history_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=71 DEFAULT CHARSET=utf8mb4 COMMENT='用户浏览记录表';

-- ----------------------------
-- Records of user_browsing_history
-- ----------------------------
INSERT INTO `user_browsing_history` VALUES ('1', '30', '39', 'category', 'recommendation', '61', '2026-09-29 00:53:50');
INSERT INTO `user_browsing_history` VALUES ('2', '24', '10', 'product_detail', 'recommendation', '64', '2026-10-11 06:53:50');
INSERT INTO `user_browsing_history` VALUES ('3', '6', '15', 'search_result', 'category', '156', '2026-09-27 21:53:50');
INSERT INTO `user_browsing_history` VALUES ('5', '2', '51', 'category', 'category', '56', '2026-10-05 08:53:50');
INSERT INTO `user_browsing_history` VALUES ('6', '17', '35', 'product_detail', 'homepage', '223', '2026-10-09 16:53:50');
INSERT INTO `user_browsing_history` VALUES ('7', '20', '16', 'recommendation', 'recommendation', '194', '2026-10-10 00:53:50');
INSERT INTO `user_browsing_history` VALUES ('8', '27', '26', 'search_result', 'recommendation', '279', '2026-10-15 07:53:50');
INSERT INTO `user_browsing_history` VALUES ('9', '7', '48', 'category', 'category', '191', '2026-10-15 07:53:50');
INSERT INTO `user_browsing_history` VALUES ('10', '23', '37', 'product_detail', 'category', '90', '2026-09-27 11:53:50');
INSERT INTO `user_browsing_history` VALUES ('11', '24', '36', 'category', 'direct', '48', '2026-09-23 03:53:50');
INSERT INTO `user_browsing_history` VALUES ('12', '9', '3', 'category', 'homepage', '171', '2026-10-02 10:53:50');
INSERT INTO `user_browsing_history` VALUES ('13', '3', '6', 'product_detail', 'category', '107', '2026-09-28 16:53:50');
INSERT INTO `user_browsing_history` VALUES ('14', '23', '41', 'search_result', 'recommendation', '248', '2026-10-15 19:53:50');
INSERT INTO `user_browsing_history` VALUES ('15', '13', '46', 'category', 'search', '271', '2026-09-29 11:53:50');
INSERT INTO `user_browsing_history` VALUES ('16', '12', '14', 'search_result', 'recommendation', '249', '2026-09-23 01:53:50');
INSERT INTO `user_browsing_history` VALUES ('17', '30', '39', 'search_result', 'recommendation', '17', '2026-09-26 21:53:50');
INSERT INTO `user_browsing_history` VALUES ('18', '10', '37', 'search_result', 'homepage', '133', '2026-10-19 04:53:50');
INSERT INTO `user_browsing_history` VALUES ('19', '15', '37', 'category', 'direct', '226', '2026-10-09 23:53:50');
INSERT INTO `user_browsing_history` VALUES ('20', '28', '30', 'recommendation', 'direct', '157', '2026-09-29 18:53:50');
INSERT INTO `user_browsing_history` VALUES ('21', '11', '14', 'product_detail', 'recommendation', '121', '2026-10-06 04:53:50');
INSERT INTO `user_browsing_history` VALUES ('22', '15', '31', 'product_detail', 'direct', '98', '2026-10-16 17:53:50');
INSERT INTO `user_browsing_history` VALUES ('23', '7', '5', 'search_result', 'category', '199', '2026-10-01 06:53:50');
INSERT INTO `user_browsing_history` VALUES ('24', '10', '10', 'category', 'category', '230', '2026-09-23 04:53:50');
INSERT INTO `user_browsing_history` VALUES ('25', '3', '38', 'search_result', 'search', '153', '2026-10-14 10:53:50');
INSERT INTO `user_browsing_history` VALUES ('26', '12', '5', 'recommendation', 'homepage', '86', '2026-10-09 08:53:50');
INSERT INTO `user_browsing_history` VALUES ('27', '1', '10', 'product_detail', 'category', '105', '2026-09-25 04:53:50');
INSERT INTO `user_browsing_history` VALUES ('28', '9', '42', 'search_result', 'homepage', '181', '2026-10-02 20:53:50');
INSERT INTO `user_browsing_history` VALUES ('29', '10', '23', 'search_result', 'direct', '244', '2026-10-12 16:53:50');
INSERT INTO `user_browsing_history` VALUES ('30', '7', '51', 'product_detail', 'direct', '73', '2026-10-16 00:53:50');
INSERT INTO `user_browsing_history` VALUES ('31', '24', '18', 'product_detail', 'search', '113', '2026-10-12 07:53:50');
INSERT INTO `user_browsing_history` VALUES ('32', '27', '17', 'product_detail', 'search', '134', '2026-10-02 09:53:50');
INSERT INTO `user_browsing_history` VALUES ('33', '12', '36', 'category', 'search', '38', '2026-10-09 14:53:50');
INSERT INTO `user_browsing_history` VALUES ('34', '23', '42', 'product_detail', 'recommendation', '207', '2026-10-17 05:53:50');
INSERT INTO `user_browsing_history` VALUES ('35', '1', '38', 'category', 'recommendation', '146', '2026-10-09 16:53:50');
INSERT INTO `user_browsing_history` VALUES ('36', '7', '27', 'product_detail', 'search', '71', '2026-10-10 10:53:50');
INSERT INTO `user_browsing_history` VALUES ('37', '13', '15', 'category', 'search', '290', '2026-10-08 22:53:50');
INSERT INTO `user_browsing_history` VALUES ('38', '23', '13', 'search_result', 'category', '299', '2026-10-07 20:53:50');
INSERT INTO `user_browsing_history` VALUES ('39', '17', '41', 'product_detail', 'homepage', '216', '2026-10-06 13:53:50');
INSERT INTO `user_browsing_history` VALUES ('40', '4', '11', 'product_detail', 'homepage', '102', '2026-09-23 09:53:50');
INSERT INTO `user_browsing_history` VALUES ('41', '18', '34', 'search_result', 'recommendation', '122', '2026-10-13 05:53:50');
INSERT INTO `user_browsing_history` VALUES ('42', '6', '7', 'search_result', 'category', '185', '2026-10-18 00:53:50');
INSERT INTO `user_browsing_history` VALUES ('43', '11', '50', 'search_result', 'search', '284', '2026-09-25 17:53:50');
INSERT INTO `user_browsing_history` VALUES ('44', '17', '25', 'category', 'search', '111', '2026-10-14 12:53:50');
INSERT INTO `user_browsing_history` VALUES ('45', '16', '23', 'product_detail', 'recommendation', '260', '2026-09-24 09:53:50');
INSERT INTO `user_browsing_history` VALUES ('46', '23', '13', 'search_result', 'homepage', '224', '2026-10-10 15:53:50');
INSERT INTO `user_browsing_history` VALUES ('47', '16', '16', 'product_detail', 'direct', '223', '2026-10-03 22:53:50');
INSERT INTO `user_browsing_history` VALUES ('48', '15', '21', 'product_detail', 'search', '199', '2026-09-24 00:53:50');
INSERT INTO `user_browsing_history` VALUES ('49', '23', '30', 'recommendation', 'category', '129', '2026-10-15 04:53:50');
INSERT INTO `user_browsing_history` VALUES ('50', '5', '24', 'category', 'search', '221', '2026-10-11 07:53:50');
INSERT INTO `user_browsing_history` VALUES ('51', '27', '9', 'category', 'category', '87', '2026-10-16 07:53:50');
INSERT INTO `user_browsing_history` VALUES ('52', '9', '31', 'recommendation', 'category', '64', '2026-10-04 21:53:50');
INSERT INTO `user_browsing_history` VALUES ('53', '15', '4', 'recommendation', 'recommendation', '25', '2026-10-11 11:53:50');
INSERT INTO `user_browsing_history` VALUES ('54', '4', '43', 'recommendation', 'homepage', '85', '2026-10-12 04:53:50');
INSERT INTO `user_browsing_history` VALUES ('55', '27', '11', 'category', 'direct', '164', '2026-10-03 10:53:50');
INSERT INTO `user_browsing_history` VALUES ('56', '17', '17', 'product_detail', 'direct', '131', '2026-09-25 13:53:50');
INSERT INTO `user_browsing_history` VALUES ('57', '30', '4', 'category', 'search', '286', '2026-10-20 18:53:50');
INSERT INTO `user_browsing_history` VALUES ('58', '28', '12', 'category', 'search', '37', '2026-10-08 14:53:50');
INSERT INTO `user_browsing_history` VALUES ('59', '27', '19', 'product_detail', 'recommendation', '174', '2026-10-05 03:53:50');
INSERT INTO `user_browsing_history` VALUES ('60', '22', '32', 'recommendation', 'direct', '220', '2026-09-26 13:53:50');
INSERT INTO `user_browsing_history` VALUES ('61', '29', '30', 'product_detail', 'category', '104', '2026-09-28 00:53:50');
INSERT INTO `user_browsing_history` VALUES ('62', '10', '41', 'category', 'search', '126', '2026-09-27 12:53:50');
INSERT INTO `user_browsing_history` VALUES ('63', '19', '38', 'recommendation', 'recommendation', '240', '2026-09-30 15:53:50');
INSERT INTO `user_browsing_history` VALUES ('64', '13', '34', 'category', 'homepage', '240', '2026-09-30 20:53:50');
INSERT INTO `user_browsing_history` VALUES ('65', '25', '42', 'product_detail', 'recommendation', '54', '2026-09-25 23:53:50');
INSERT INTO `user_browsing_history` VALUES ('66', '5', '24', 'search_result', 'category', '56', '2026-10-01 16:53:50');
INSERT INTO `user_browsing_history` VALUES ('67', '17', '13', 'product_detail', 'direct', '187', '2026-10-13 18:53:50');
INSERT INTO `user_browsing_history` VALUES ('68', '22', '32', 'search_result', 'recommendation', '105', '2026-09-22 19:53:50');
INSERT INTO `user_browsing_history` VALUES ('69', '23', '28', 'product_detail', 'category', '97', '2026-09-22 18:53:50');
INSERT INTO `user_browsing_history` VALUES ('70', '15', '25', 'product_detail', 'recommendation', '23', '2026-10-02 07:53:50');

-- ----------------------------
-- Table structure for user_favorites
-- ----------------------------
DROP TABLE IF EXISTS `user_favorites`;
CREATE TABLE `user_favorites` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `product_id` int(11) NOT NULL COMMENT '商品ID',
  `status` enum('active','cancelled') DEFAULT 'active' COMMENT '状态',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_product` (`user_id`,`product_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `user_favorites_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_favorites_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=117 DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

-- ----------------------------
-- Records of user_favorites
-- ----------------------------
INSERT INTO `user_favorites` VALUES ('1', '13', '13', 'active', '2026-09-28 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('2', '25', '15', 'active', '2026-09-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('4', '5', '4', 'active', '2026-10-02 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('5', '27', '31', 'active', '2026-10-14 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('6', '31', '9', 'active', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('7', '10', '13', 'active', '2026-10-16 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('8', '17', '48', 'active', '2026-09-27 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('9', '3', '7', 'active', '2026-10-13 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('10', '22', '27', 'active', '2026-10-12 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('11', '24', '20', 'active', '2026-10-12 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('12', '24', '8', 'active', '2026-10-19 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('13', '10', '25', 'active', '2026-10-17 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('14', '15', '28', 'active', '2026-10-03 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('15', '13', '35', 'active', '2026-10-04 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('16', '4', '17', 'active', '2026-09-30 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('17', '11', '33', 'active', '2026-10-22 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('18', '16', '47', 'active', '2026-10-13 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('19', '2', '45', 'active', '2026-10-12 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('20', '5', '10', 'active', '2026-10-07 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('21', '13', '28', 'active', '2026-10-16 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('22', '6', '26', 'active', '2026-10-21 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('23', '5', '28', 'active', '2026-10-15 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('24', '7', '45', 'active', '2026-10-07 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('25', '19', '10', 'active', '2026-10-20 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('26', '29', '35', 'active', '2026-10-22 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('27', '2', '6', 'active', '2026-10-20 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('28', '29', '47', 'active', '2026-10-12 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('29', '21', '20', 'active', '2026-10-04 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('30', '28', '39', 'active', '2026-09-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('31', '12', '40', 'active', '2026-10-20 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('32', '25', '44', 'active', '2026-10-03 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('33', '12', '28', 'active', '2026-10-20 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('34', '2', '24', 'active', '2026-10-04 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('35', '22', '46', 'active', '2026-09-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('36', '17', '22', 'active', '2026-10-05 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('37', '18', '7', 'active', '2026-09-29 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('38', '5', '51', 'active', '2026-10-23 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('39', '15', '22', 'active', '2026-10-21 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('40', '12', '31', 'active', '2026-10-16 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('41', '19', '30', 'active', '2026-10-09 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('42', '15', '9', 'active', '2026-09-26 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('43', '5', '25', 'active', '2026-10-04 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('44', '8', '8', 'active', '2026-09-24 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('45', '17', '4', 'active', '2026-10-20 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('46', '19', '36', 'active', '2026-09-27 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('47', '30', '4', 'active', '2026-09-24 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('48', '3', '37', 'active', '2026-10-13 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('49', '22', '26', 'active', '2026-09-25 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('50', '31', '40', 'active', '2026-09-25 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('51', '20', '8', 'active', '2026-10-17 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('52', '4', '45', 'active', '2026-09-24 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('53', '13', '49', 'active', '2026-10-09 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('54', '29', '33', 'active', '2026-09-25 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('55', '21', '31', 'active', '2026-10-01 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('56', '17', '16', 'active', '2026-10-12 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('57', '23', '48', 'active', '2026-10-15 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('58', '3', '45', 'active', '2026-10-17 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('59', '12', '3', 'active', '2026-10-12 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('60', '19', '28', 'active', '2026-10-14 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('61', '17', '46', 'active', '2026-10-04 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('62', '24', '27', 'active', '2026-10-15 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('63', '16', '30', 'active', '2026-10-10 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('64', '13', '37', 'active', '2026-10-16 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('66', '2', '26', 'active', '2026-10-08 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('67', '18', '3', 'active', '2026-10-01 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('68', '24', '26', 'active', '2026-10-16 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('69', '16', '22', 'active', '2026-10-10 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('70', '13', '47', 'active', '2026-10-14 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('71', '7', '34', 'active', '2026-10-18 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('72', '15', '23', 'active', '2026-10-04 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('73', '29', '12', 'active', '2026-10-03 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('74', '21', '21', 'active', '2026-10-17 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('75', '2', '3', 'active', '2026-09-30 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('76', '15', '11', 'active', '2026-09-27 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('77', '6', '40', 'active', '2026-09-28 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('78', '8', '25', 'active', '2026-09-29 15:53:50', '2026-10-23 15:53:50');
INSERT INTO `user_favorites` VALUES ('79', '12', '48', 'active', '2026-09-24 19:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('80', '25', '19', 'active', '2026-10-08 04:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('81', '27', '39', 'active', '2026-10-08 10:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('82', '22', '48', 'active', '2026-10-17 19:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('84', '23', '45', 'active', '2026-10-14 22:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('85', '12', '43', 'active', '2026-10-03 09:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('86', '31', '43', 'active', '2026-10-07 20:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('87', '14', '50', 'active', '2026-09-26 13:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('88', '20', '9', 'active', '2026-10-08 03:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('89', '21', '8', 'active', '2026-10-16 13:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('90', '6', '43', 'active', '2026-10-01 04:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('91', '3', '4', 'active', '2026-10-05 11:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('92', '9', '43', 'active', '2026-09-29 01:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('93', '10', '8', 'active', '2026-10-22 22:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('94', '22', '9', 'active', '2026-10-09 16:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('95', '12', '22', 'active', '2026-10-20 12:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('96', '29', '51', 'active', '2026-10-07 11:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('98', '14', '30', 'active', '2026-10-11 19:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('99', '5', '19', 'active', '2026-09-29 21:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('100', '29', '48', 'active', '2026-10-12 02:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('101', '5', '44', 'active', '2026-10-05 09:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('102', '16', '51', 'active', '2026-10-10 17:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('103', '8', '17', 'active', '2026-10-03 22:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('104', '27', '12', 'active', '2026-10-08 13:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('105', '6', '38', 'active', '2026-10-21 05:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('106', '10', '4', 'active', '2026-10-04 19:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('107', '17', '30', 'active', '2026-10-18 07:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('108', '31', '50', 'active', '2026-10-23 12:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('109', '29', '25', 'active', '2026-10-18 00:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('110', '31', '20', 'active', '2026-09-24 02:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('112', '9', '18', 'active', '2026-10-10 08:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('113', '16', '38', 'active', '2026-10-03 13:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('115', '25', '50', 'active', '2026-10-21 22:54:07', '2026-10-23 15:54:07');
INSERT INTO `user_favorites` VALUES ('116', '6', '33', 'active', '2026-10-05 22:54:07', '2026-10-23 15:54:07');

-- ----------------------------
-- Table structure for user_search_history
-- ----------------------------
DROP TABLE IF EXISTS `user_search_history`;
CREATE TABLE `user_search_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `search_keyword` varchar(200) NOT NULL COMMENT '搜索关键词',
  `search_results_count` int(11) DEFAULT '0' COMMENT '搜索结果数量',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_search_keyword` (`search_keyword`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `user_search_history_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COMMENT='用户搜索历史表';

-- ----------------------------
-- Records of user_search_history
-- ----------------------------
INSERT INTO `user_search_history` VALUES ('1', '15', '扫地机器人', '9', '2026-10-19 20:53:50');
INSERT INTO `user_search_history` VALUES ('2', '9', '连衣裙', '24', '2026-09-26 20:53:50');
INSERT INTO `user_search_history` VALUES ('3', '28', '华为', '40', '2026-10-05 07:53:50');
INSERT INTO `user_search_history` VALUES ('4', '23', '空气净化器', '10', '2026-09-30 14:53:50');
INSERT INTO `user_search_history` VALUES ('5', '4', 'iPhone', '12', '2026-10-21 12:53:50');
INSERT INTO `user_search_history` VALUES ('6', '31', '电动牙刷', '9', '2026-09-26 19:53:50');
INSERT INTO `user_search_history` VALUES ('7', '18', '手机', '43', '2026-10-10 19:53:50');
INSERT INTO `user_search_history` VALUES ('8', '12', '连衣裙', '26', '2026-10-18 09:53:50');
INSERT INTO `user_search_history` VALUES ('9', '3', '牛奶', '23', '2026-10-05 20:53:50');
INSERT INTO `user_search_history` VALUES ('10', '25', '机械键盘', '1', '2026-10-04 09:53:50');
INSERT INTO `user_search_history` VALUES ('11', '22', '羽绒服', '25', '2026-09-27 20:53:50');
INSERT INTO `user_search_history` VALUES ('12', '11', '耳机', '38', '2026-10-16 09:53:50');
INSERT INTO `user_search_history` VALUES ('13', '25', 'AirPods', '50', '2026-09-26 03:53:50');
INSERT INTO `user_search_history` VALUES ('14', '9', '笔记本', '20', '2026-09-23 00:53:50');
INSERT INTO `user_search_history` VALUES ('15', '25', '巧克力', '39', '2026-10-09 06:53:50');
INSERT INTO `user_search_history` VALUES ('16', '7', '运动鞋', '33', '2026-10-11 21:53:50');
INSERT INTO `user_search_history` VALUES ('17', '2', '咖啡', '41', '2026-10-02 14:53:50');
INSERT INTO `user_search_history` VALUES ('18', '1', '运动鞋', '15', '2026-10-15 06:53:50');
INSERT INTO `user_search_history` VALUES ('19', '6', '口红', '23', '2026-10-21 23:53:50');
INSERT INTO `user_search_history` VALUES ('20', '8', 'iPad', '22', '2026-09-28 01:53:50');
INSERT INTO `user_search_history` VALUES ('21', '9', '平板', '24', '2026-10-04 07:53:50');
INSERT INTO `user_search_history` VALUES ('22', '15', 'iPhone', '15', '2026-10-09 23:53:50');
INSERT INTO `user_search_history` VALUES ('23', '4', '耳机', '22', '2026-09-30 12:53:50');
INSERT INTO `user_search_history` VALUES ('24', '25', 'Samsung', '8', '2026-10-01 18:53:50');
INSERT INTO `user_search_history` VALUES ('25', '9', '空气净化器', '25', '2026-10-04 15:53:50');
INSERT INTO `user_search_history` VALUES ('26', '9', '空气净化器', '35', '2026-10-17 10:53:50');
INSERT INTO `user_search_history` VALUES ('27', '30', '平板', '22', '2026-10-09 10:53:50');
INSERT INTO `user_search_history` VALUES ('28', '1', 'iPad', '31', '2026-09-26 03:53:50');
INSERT INTO `user_search_history` VALUES ('29', '28', '华为', '13', '2026-10-14 01:53:50');
INSERT INTO `user_search_history` VALUES ('30', '4', 'Samsung', '6', '2026-09-25 23:53:50');
INSERT INTO `user_search_history` VALUES ('31', '14', '护肤', '40', '2026-10-11 12:53:50');
INSERT INTO `user_search_history` VALUES ('32', '15', '羽绒服', '21', '2026-09-28 07:53:50');
INSERT INTO `user_search_history` VALUES ('33', '20', '蓝牙音箱', '29', '2026-10-05 21:53:50');
INSERT INTO `user_search_history` VALUES ('34', '6', 'AirPods', '1', '2026-10-15 13:53:50');
INSERT INTO `user_search_history` VALUES ('35', '8', '蓝牙音箱', '2', '2026-10-02 01:53:50');
INSERT INTO `user_search_history` VALUES ('36', '30', '巧克力', '32', '2026-10-20 14:53:50');
INSERT INTO `user_search_history` VALUES ('37', '19', '华为', '12', '2026-10-07 21:53:50');
INSERT INTO `user_search_history` VALUES ('38', '22', '扫地机器人', '36', '2026-10-04 16:53:50');
INSERT INTO `user_search_history` VALUES ('39', '4', 'MacBook', '31', '2026-09-25 07:53:50');
INSERT INTO `user_search_history` VALUES ('40', '27', '电动牙刷', '27', '2026-10-04 03:53:50');
INSERT INTO `user_search_history` VALUES ('41', '28', 'Samsung', '13', '2026-09-30 12:53:50');
INSERT INTO `user_search_history` VALUES ('42', '26', '面膜', '7', '2026-10-11 09:53:50');
INSERT INTO `user_search_history` VALUES ('43', '12', '手机', '33', '2026-10-08 10:53:50');
INSERT INTO `user_search_history` VALUES ('44', '9', '羽绒服', '35', '2026-09-25 23:53:50');
INSERT INTO `user_search_history` VALUES ('45', '1', 'iPhone', '39', '2026-10-13 07:53:50');
INSERT INTO `user_search_history` VALUES ('46', '13', '运动鞋', '9', '2026-10-02 12:53:50');
INSERT INTO `user_search_history` VALUES ('47', '11', '羽绒服', '24', '2026-09-30 04:53:50');
INSERT INTO `user_search_history` VALUES ('48', '26', '牛仔裤', '28', '2026-10-16 16:53:50');
INSERT INTO `user_search_history` VALUES ('49', '10', '华为', '37', '2026-10-23 00:53:50');
INSERT INTO `user_search_history` VALUES ('50', '13', '牛仔裤', '17', '2026-10-01 12:53:50');
INSERT INTO `user_search_history` VALUES ('51', '1', '华为', '14', '2026-09-25 09:53:50');
INSERT INTO `user_search_history` VALUES ('52', '12', '电动牙刷', '18', '2026-10-06 14:53:50');
INSERT INTO `user_search_history` VALUES ('53', '18', '口红', '42', '2026-10-04 23:53:50');
INSERT INTO `user_search_history` VALUES ('54', '9', '面膜', '34', '2026-10-22 22:53:50');
INSERT INTO `user_search_history` VALUES ('55', '16', '平板', '42', '2026-10-03 18:53:50');
INSERT INTO `user_search_history` VALUES ('56', '14', 'MacBook', '40', '2026-10-14 03:53:50');
INSERT INTO `user_search_history` VALUES ('57', '7', '咖啡', '2', '2026-10-08 03:53:50');
INSERT INTO `user_search_history` VALUES ('58', '15', '咖啡', '44', '2026-10-04 12:53:50');
INSERT INTO `user_search_history` VALUES ('59', '15', '面膜', '45', '2026-09-28 02:53:50');
INSERT INTO `user_search_history` VALUES ('60', '24', '运动鞋', '18', '2026-10-03 11:53:50');
INSERT INTO `user_search_history` VALUES ('61', '27', 'iPhone', '28', '2026-10-13 12:53:50');
INSERT INTO `user_search_history` VALUES ('62', '28', '手机', '17', '2026-10-23 04:53:50');
INSERT INTO `user_search_history` VALUES ('63', '21', '笔记本', '17', '2026-09-27 22:53:50');

SET FOREIGN_KEY_CHECKS=1;
