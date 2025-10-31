from django.urls import path
from . import views

urlpatterns = [
    path('login/', views.login_api, name='login'),
    path('register/', views.register_api, name='register'),
    path('profile/', views.profile_api, name='profile'),
]
