<?php

namespace App\Controller\Admin;

use App\Entity\User;
use App\Entity\Truck;
use App\Entity\Reservation;
use App\Entity\Notification;
use App\Entity\Carton;
use App\Entity\InventoryItem;
use EasyCorp\Bundle\EasyAdminBundle\Config\Dashboard;
use EasyCorp\Bundle\EasyAdminBundle\Config\MenuItem;
use EasyCorp\Bundle\EasyAdminBundle\Controller\AbstractDashboardController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Annotation\Route;

class DashboardController extends AbstractDashboardController
{
    #[Route('/admin', name: 'admin')]
    public function index(): Response
    {
        return parent::index();
    }

    public function configureDashboard(): Dashboard
    {
        return Dashboard::new()
            ->setTitle('Haraka Move Admin');
    }

    public function configureMenuItems(): iterable
    {
        yield MenuItem::linkToDashboard('Dashboard', 'fa fa-home');
        yield MenuItem::linkToCrud('Users', 'fas fa-user', User::class);
        yield MenuItem::linkToCrud('Trucks', 'fas fa-truck', Truck::class);
        yield MenuItem::linkToCrud('Reservations', 'fas fa-calendar', Reservation::class);
        yield MenuItem::linkToCrud('Notifications', 'fas fa-bell', Notification::class);
        yield MenuItem::linkToCrud('Cartons', 'fas fa-box', Carton::class);
        yield MenuItem::linkToCrud('Inventory Items', 'fas fa-cube', InventoryItem::class);
    }
}
